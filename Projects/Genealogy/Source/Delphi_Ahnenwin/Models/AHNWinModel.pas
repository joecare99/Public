unit AHNWinModel;

interface

uses Classes, AHNPersonenlisteVertrag, AHNPersonenDaten, AHNPlausibilitaetsVertrag,
  AHNVorfahrenVertrag, AHNFamilienVerknuepfungVertrag,
  AHNListenFortschrittVertrag, AHNSicherungVertrag, AHNAdoptionVertrag;

type
  TAdoptionsAuswahlZustand = record
    AlterStatus, Art: string;
    Person, Vater: Integer;
    Abgebrochen: Boolean;
  end;
  TAdoptionsAuswahlModel = class
  public
    class function IstArtZulaessig(const AArt: string): Boolean; static;
    class function WartetAufVater(const AZustand: TAdoptionsAuswahlZustand):
      Boolean; static;
    class procedure BeendeAuswahl(var AZustand: TAdoptionsAuswahlZustand); static;
  end;
  TBeziehungsPersonDarstellen = function(ANummer: Integer;
    const AName, AVornamen: string): Integer of object;
  TBeziehungsPersonenModel = class
  private
    FPersonen: string;
  public
    function MerkePerson(ANummer: Integer): Boolean;
  end;
  TElterngeschwisterModel = class
  private
    FMaenner, FFrauen: string;
  public
    procedure FuegeHinzu(ANummer, AAusgeschlossen: Integer;
      const AGeschlecht: string; ADuplikatePruefen: Boolean);
    property Maenner: string read FMaenner;
    property Frauen: string read FFrauen;
  end;
  TVerwandtschaftsKette = class
  private
    FWert: string;
  public
    procedure FuegeHinzu(ANummer: Integer; ADuplikatePruefen: Boolean);
    property Wert: string read FWert;
  end;
  TVerwandtenRasterzeile = record
    Nummer: Integer;
    Spalte: array[0..3] of string;
  end;
  TVorfahrenlaufModel = class
  private
    FBasis, FGrenze, FElternAnzahl, FZaehler: Integer;
    FNummern: string;
  public
    constructor Create(ABasis, AGrenze, AStartnummer: Integer);
    procedure MerkeElternteil(ANummer: Integer);
    function InnerhalbGrenze(AKek: Extended): Boolean;
    function Weiter(AKek: Extended): Boolean;
    function Generation(AKek: Extended): Integer;
    function PersonenAnzahl: Integer;
  end;
  TVorfahrenDuplikateModel = class
  private
    FNummern: string;
  public
    function IstDuplikat(ANummer: Integer): Boolean;
  end;
  TVorfahrenAusgabeModel = class
  public
    class function GenerationsAktion(AKek: Double; ABasis, AGrenze,
      AGeneration: Integer): TVorfahrenGenerationsAktion; static;
    class function NeueNamensgruppe(const AName: string;
      var ALetzterName: string): Boolean; static;
  end;
  TSpitzVorfahrenlaufModel = class
  private
    FGrenze, FLaufnummer, FPersonen, FSuchindex, FGeneration,
      FHoechsteGeneration: Integer;
    FNummern: string;
  public
    constructor Create(AGrenze: Integer);
    function BeginneZeile(AKekr: Double): Boolean;
    function ReserviereElternteil(ANummer: Integer): Boolean;
    procedure MerkeElternteil(ANummer: Integer);
    function NeueHoechsteGeneration: Boolean;
    function LeseLaufnummer: Integer;
    function LesePersonen: Integer;
    function LeseSuchindex: Integer;
    function LeseGeneration: Integer;
    property Laufnummer: Integer read LeseLaufnummer;
    property Personen: Integer read LesePersonen;
    property Suchindex: Integer read LeseSuchindex;
    property Generation: Integer read LeseGeneration;
    property Nummern: string read FNummern;
  end;
  TFamilienNummerierung = class
  private
    FGruppe, FAnzahl: Integer;
  public
    procedure Beginne(AGruppe: Integer);
    function NaechsteNummer(AGruppe: Integer): string;
    class function Indexjahr(const AGeburtsjahr, ATaufjahr: string): string; static;
  end;
  TPlausibilitaetsModel = class
  public
    class procedure PruefeGrunddaten(ANummer: Integer;
      const ADaten: TPlausibilitaetsGrunddaten; var AAnzahl: Integer;
      AZeile: TPlausibilitaetszeileEmpfaenger); static;
    class procedure PruefeLebensdaten(ANummer: Integer;
      const ADaten: TPlausibilitaetsLebensdaten; var AAnzahl: Integer;
      AZeile: TPlausibilitaetszeileEmpfaenger); static;
    class procedure PruefeElternteil(ANummer: Integer; AVater: Boolean;
      const ADaten: TPlausibilitaetsElternteil; var AAnzahl: Integer;
      AZeile: TPlausibilitaetszeileEmpfaenger); static;
    class procedure PruefeEhe(ANummer: Integer;
      const ADaten: TPlausibilitaetsEhe; var AAnzahl: Integer;
      AZeile: TPlausibilitaetszeileEmpfaenger); static;
    class procedure PruefePartnergeschlecht(ANummer: Integer;
      const AGeschlecht, APartnergeschlecht: string; var AAnzahl: Integer;
      AZeile: TPlausibilitaetszeileEmpfaenger); static;
    class procedure PruefeElterngeburt(ANummer, AKindjahr: Integer;
      AVater: Boolean; const AElternjahr: string; var AAnzahl: Integer;
      AZeile: TPlausibilitaetszeileEmpfaenger); static;
    class function Monatszahl(const AJahr, AMonat: string): Integer; static;
    class procedure PruefeElternsterbemonat(ANummer, AKindmonate,
      AElternmonate: Integer; AVater: Boolean; var AAnzahl: Integer;
      AZeile: TPlausibilitaetszeileEmpfaenger); static;
    class procedure PruefeElternsterbejahr(ANummer, AElternjahr: Integer;
      AVater: Boolean; const AKindjahr: string; var AAnzahl: Integer;
      AZeile: TPlausibilitaetszeileEmpfaenger); static;
  end;

  TFamilienAuswahlModel = class
  private
    FArt: TFamilienVerknuepfung;
    FBezug: Integer;
  public
    procedure Leeren;
    property Art: TFamilienVerknuepfung read FArt write FArt;
    property Bezug: Integer read FBezug write FBezug;
  end;

  TFamilienVerknuepfungModel = class
  public
    class procedure PruefeAuswahl(AArt: TFamilienVerknuepfung;
      ABezug, ANummer: Integer); static;
    class function Elternfeld(AArt: TFamilienVerknuepfung;
      const AGeschlecht: string): string; static;
    class function WaehleElternfeld(AArt: TFamilienVerknuepfung;
      ABezug, ANummer, AVater, AMutter: Integer;
      const AElternfeld: string): string; static;
    class function FuehrtZuKreis(AElternteil, AKind: Integer;
      AElternAbfrage: TElternAbfrage): Boolean; static;
  end;
  TPersonenWochentagAbfrage =
    function(ADatum: TAHNPersonenDatum): string of object;
  TBerufRegistrieren = procedure(const ABeruf: string) of object;
  THofnameRegistrieren = procedure(const AHofname: string) of object;
  TPersonenVornamenVerlassen =
    procedure(const AVornamen: string; AEntwurfAktiv: Boolean) of object;
  TPersonenEintragVornamenVerlassen =
    procedure(const AVornamen: string) of object;

  TElternModel = class
  private
    FDaten: TPersonenElternDaten;
  public
    procedure SetzeDaten(const ADaten: TPersonenElternDaten);
    function NeutraleEltern: Boolean;
    class function SindNeutraleEltern(
      const ADaten: TPersonenElternDaten): Boolean; static;
  end;

  TPersonenElternAnzeige = record
    NeutraleEltern: Boolean;
    VaterText, MutterText, AdoptivvaterText, AdoptivmutterText: string;
    AdoptivvaterHinweis, AdoptivmutterHinweis: string;
    VaterNummer, MutterNummer, AdoptivvaterSprungnummer,
      AdoptivmutterSprungnummer: Integer;
    AdoptivvaterSichtbar, AdoptivmutterSichtbar: Boolean;
  end;

  TPersonenKindRasterzeile = record
    Nummer: Integer;
    Spalte: array[0..5] of string;
  end;

  TKindHerkunft = (khPrimaer, khZusatz, khAdoptiv);
  TKindEintrag = record
    Daten: TPersonenKindDaten;
    Beziehungen: TKindBeziehungen;
    Herkunft: TKindHerkunft;
    PartnerNummer: Integer;
  end;
  TKindEintraege = array of TKindEintrag;

  TKindSammlung = class
  private
    FEintraege: TKindEintraege;
    FZusatzKinder, FHatAdoptiv: Boolean;
    function Finde(ANummer: Integer): Integer;
    procedure Anhaengen(const AKind: TPersonenKindDaten;
      ABeziehungen: TKindBeziehungen; AHerkunft: TKindHerkunft;
      APartnerNummer: Integer);
  public
    procedure Sammle(const APrimaer, AZusatz, AAdoptiv: TPersonenKinder;
      APerson: Integer; const AGeschlecht: string);
    procedure FuegePrimaerHinzu(const AKind: TPersonenKindDaten;
      const AGeschlecht: string);
    procedure FuegeZusatzHinzu(const AKind: TPersonenKindDaten;
      APerson: Integer);
    procedure FuegeAdoptivHinzu(const AKind: TPersonenKindDaten);
    function Eintraege: TKindEintraege;
    property ZusatzKinder: Boolean read FZusatzKinder;
    property HatAdoptiv: Boolean read FHatAdoptiv;
  end;

  TErgebniszeilenArt = (ezaBeziehung, ezaPlausibilitaet);
  TErgebniszeile = record
    Art: TErgebniszeilenArt;
    Nummer: Integer;
    Name, Vornamen, Meldung: string;
  end;

  TErgebnislistenModel = class
  private
    FZeilen: array of TErgebniszeile;
  public
    procedure Leeren;
    function FuegeBeziehungHinzu(ANummer: Integer;
      const AName, AVornamen: string): Integer;
    function FuegePlausibilitaetHinzu(ANummer: Integer;
      const AMeldung: string): Integer;
    function Zeile(AIndex: Integer): TErgebniszeile;
  end;

  TFamilienMenueEingabe = record
    DatensatzAktiv, PersonenEntwurfAktiv, NeutraleEltern: Boolean;
    KindSprungziel, KindAdoptiert, VerbindungsSprungziel: Boolean;
    PersonNummer, VaterNummer, MutterNummer: Integer;
    Geschlecht: string;
  end;

  TFamilienMenueZustand = record
    NeuAllgemein, NeuVater, NeuMutter, NeuKind, NeuPartner,
      NeuGeschwister, Verbinden, VerbindenVater, VerbindenMutter,
      VerbindenKind, VerbindenPartner, VaterEntfernen, MutterEntfernen,
      KindEntfernen, PartnerEntfernen: Boolean;
  end;

  TFamilienMenueAktion = record
    Bezug, Ziel: Integer;
    Art: TFamilienMenueArt;
    Trennen: Boolean;
    Praefix, Name: string;
  end;
  TFamilienMenueAktionen = array of TFamilienMenueAktion;

  TFamilienAktionenModel = class
  private
    FAktionen: TFamilienMenueAktionen;
    procedure FuegeHinzu(ABezug, AZiel: Integer; AArt: TFamilienMenueArt;
      const APraefix, AName: string; ATrennen: Boolean);
  public
    procedure Leeren;
    procedure Paar(ABezug, AZiel: Integer; AArt: TFamilienMenueArt;
      const APraefix, AName: string; ATrennbar: Boolean = True);
    function Anzahl: Integer;
    function Aktion(AIndex: Integer): TFamilienMenueAktion;
  end;

  TFamilienMenueModel = class
  public
    class function Berechne(const AEingabe: TFamilienMenueEingabe):
      TFamilienMenueZustand; static;
  end;

  TOrtEingabeModel = class
  private
    FQuelle: TObject;
    FWert: string;
    FPerson, FPartner: Integer;
  public
    procedure Merken(AQuelle: TObject; const AWert: string;
      APerson, APartner: Integer);
    procedure Vergessen(AQuelle: TObject);
    function GleicheEingabe(AQuelle: TObject; APerson, APartner: Integer): Boolean;
    function Abschliessen(AQuelle: TObject; const AWert: string;
      APerson, APartner: Integer; APartnerPruefen: Boolean): Boolean;
  end;

  TAHNWinModel = class
  public
    class function ErsetzeErstesNamenskomma(const AText: string): string; static;
    class function SuchtrefferKindEltern(const AGeschlecht: string;
      APerson, APartner: Integer): TKindElternZuordnung; static;
    class function SuchtrefferElternfeld(const AGeschlecht: string): string; static;
    class function PasstPartnersucheMann(const ASuche, AName,
      AGeschlecht: string): Boolean; static;
    class function PasstPartnersucheVorname(const ASuche, AVorname: string):
      Boolean; static;
    class function PersonenAlter(gebtag, gebmonat, gebjahr: string;
      stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string): string; static;
    class function WochentagName(const ADatum: AnsiString): AnsiString; static;
  end;

procedure SetzeAdoptionswerte(const AArt: string;
  AVater, ANummer: Integer; ASetzen: TAdoptionswertSetzen);
function StandardPlausibilitaetsRegeln: TPlausibilitaetsRegeln;
function VorfahrenGenerationsAktion(AKek: Double; ABasis, AGrenze,
  AGeneration: Integer): TVorfahrenGenerationsAktion;
function VorfahrenNeueNamensgruppe(const AName: string;
  var ALetzterName: string): Boolean;
function StandardFamilienVerknuepfungRegeln: TFamilienVerknuepfungRegeln;
function ErzeugeFamiliennummerierungsRegeln(
  ANummerierung: TFamilienNummerierung): TFamiliennummerierungsRegeln;
function ErzeugeVorfahrenlaufRegeln(
  ALauf: TVorfahrenlaufModel): TVorfahrenlaufRegeln;
function ErzeugeSpitzVorfahrenlaufRegeln(
  ALauf: TSpitzVorfahrenlaufModel): TSpitzVorfahrenlaufRegeln;
function PartnersucheMann(const ASuche, AName, AGeschlecht: string): Boolean;
function PartnersucheVorname(const ASuche, AVorname: string): Boolean;
function ErsetzeErstesNamenskomma(const AText: string): string;
function SuchtrefferKindEltern(const AGeschlecht: string;
  APerson, APartner: Integer): TKindElternZuordnung;
function SuchtrefferElternfeld(const AGeschlecht: string): string;

implementation

uses SysUtils, DateUtils, StrUtils, AHNHelpers;

procedure PlausGrunddaten(ANummer: Integer;
  const ADaten: TPlausibilitaetsGrunddaten; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  TPlausibilitaetsModel.PruefeGrunddaten(ANummer, ADaten, AAnzahl, AZeile);
end;

procedure PlausLebensdaten(ANummer: Integer;
  const ADaten: TPlausibilitaetsLebensdaten; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  TPlausibilitaetsModel.PruefeLebensdaten(ANummer, ADaten, AAnzahl, AZeile);
end;

procedure PlausElternteil(ANummer: Integer; AVater: Boolean;
  const ADaten: TPlausibilitaetsElternteil; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  TPlausibilitaetsModel.PruefeElternteil(ANummer, AVater, ADaten, AAnzahl, AZeile);
end;

procedure PlausEhe(ANummer: Integer; const ADaten: TPlausibilitaetsEhe;
  var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  TPlausibilitaetsModel.PruefeEhe(ANummer, ADaten, AAnzahl, AZeile);
end;

procedure PlausPartner(ANummer: Integer;
  const AGeschlecht, APartnergeschlecht: string; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  TPlausibilitaetsModel.PruefePartnergeschlecht(ANummer, AGeschlecht,
    APartnergeschlecht, AAnzahl, AZeile);
end;

procedure PlausElterngeburt(ANummer, AKindjahr: Integer; AVater: Boolean;
  const AElternjahr: string; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  TPlausibilitaetsModel.PruefeElterngeburt(ANummer, AKindjahr, AVater,
    AElternjahr, AAnzahl, AZeile);
end;

function PlausMonatszahl(const AJahr, AMonat: string): Integer;
begin
  Result := TPlausibilitaetsModel.Monatszahl(AJahr, AMonat);
end;

procedure PlausElternsterbemonat(ANummer, AKindmonate, AElternmonate: Integer;
  AVater: Boolean; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  TPlausibilitaetsModel.PruefeElternsterbemonat(ANummer, AKindmonate,
    AElternmonate, AVater, AAnzahl, AZeile);
end;

procedure PlausElternsterbejahr(ANummer, AElternjahr: Integer; AVater: Boolean;
  const AKindjahr: string; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  TPlausibilitaetsModel.PruefeElternsterbejahr(ANummer, AElternjahr, AVater,
    AKindjahr, AAnzahl, AZeile);
end;

function StandardPlausibilitaetsRegeln: TPlausibilitaetsRegeln;
begin
  Result.Grunddaten := PlausGrunddaten;
  Result.Lebensdaten := PlausLebensdaten;
  Result.Elternteil := PlausElternteil;
  Result.Ehe := PlausEhe;
  Result.Partner := PlausPartner;
  Result.Elterngeburt := PlausElterngeburt;
  Result.Monatszahl := PlausMonatszahl;
  Result.Elternsterbemonat := PlausElternsterbemonat;
  Result.Elternsterbejahr := PlausElternsterbejahr;
end;

class function TAHNWinModel.ErsetzeErstesNamenskomma(const AText: string): string;
begin
  Result := AHNWinModel.ErsetzeErstesNamenskomma(AText);
end;

function ErsetzeErstesNamenskomma(const AText: string): string;
var
  Position: Integer;
begin
  Result := AText;
  Position := Pos(',', Result);
  if Position > 0 then Result[Position] := ' ';
end;

class function TAHNWinModel.SuchtrefferKindEltern(const AGeschlecht: string;
  APerson, APartner: Integer): TKindElternZuordnung;
begin
  Result := AHNWinModel.SuchtrefferKindEltern(AGeschlecht, APerson, APartner);
end;

function SuchtrefferKindEltern(const AGeschlecht: string;
  APerson, APartner: Integer): TKindElternZuordnung;
var
  Geschlecht: string;
begin
  Result.Setzen := True;
  Result.Vater := 0;
  Result.Mutter := 0;
  Geschlecht := UpperCase(Copy(AGeschlecht, 1, 1));
  if Geschlecht = 'M' then
  begin
    Result.Vater := APerson;
    Result.Mutter := APartner;
  end
  else if Geschlecht = 'W' then
  begin
    Result.Vater := APartner;
    Result.Mutter := APerson;
  end
  else
    Result.Setzen := False;
end;

class function TAHNWinModel.SuchtrefferElternfeld(
  const AGeschlecht: string): string;
begin
  Result := AHNWinModel.SuchtrefferElternfeld(AGeschlecht);
end;

function SuchtrefferElternfeld(const AGeschlecht: string): string;
begin
  Result := UpperCase(AGeschlecht);
  if (Result <> 'M') and (Result <> 'W') then Result := '';
end;

class function TAHNWinModel.PasstPartnersucheMann(const ASuche, AName,
  AGeschlecht: string): Boolean;
begin
  Result := PartnersucheMann(ASuche, AName, AGeschlecht);
end;

function PartnersucheMann(const ASuche, AName, AGeschlecht: string): Boolean;
begin
  Result := (Pos(UpperCase(ASuche), UpperCase(AName)) > 0) and
    (AGeschlecht = 'M');
end;

class function TAHNWinModel.PasstPartnersucheVorname(const ASuche,
  AVorname: string): Boolean;
begin
  Result := PartnersucheVorname(ASuche, AVorname);
end;

function PartnersucheVorname(const ASuche, AVorname: string): Boolean;
begin
  Result := Pos(UpperCase(ASuche), UpperCase(AVorname)) > 0;
end;

function TBeziehungsPersonenModel.MerkePerson(ANummer: Integer): Boolean;
begin
  { Das Original sucht auch Teilnummern innerhalb der bisherigen Liste. }
  Result := Pos(IntToStr(ANummer), FPersonen) = 0;
  if Result then
    FPersonen := FPersonen + IntToStr(ANummer) + '*';
end;

constructor TSpitzVorfahrenlaufModel.Create(AGrenze: Integer);
begin
  inherited Create;
  FGrenze := AGrenze;
  FLaufnummer := 1;
  FPersonen := 1;
  FSuchindex := 1;
end;

function TVorfahrenDuplikateModel.IstDuplikat(ANummer: Integer): Boolean;
var
  Nummer: string;
begin
  Nummer := Zahl6(ANummer);
  Result := Pos(Nummer, FNummern) > 0;
  if not Result then FNummern := '*' + Nummer + FNummern;
end;

class function TVorfahrenAusgabeModel.GenerationsAktion(AKek: Double;
  ABasis, AGrenze, AGeneration: Integer): TVorfahrenGenerationsAktion;
begin
  if Exp(AGeneration * Ln(2)) > Round(AKek / ABasis) then
    Result := vgaWeiter
  else if Exp(AGrenze * Ln(2)) > Round(AKek / ABasis) then
    Result := vgaUeberschrift
  else
    Result := vgaEnde;
end;

function VorfahrenGenerationsAktion(AKek: Double; ABasis, AGrenze,
  AGeneration: Integer): TVorfahrenGenerationsAktion;
begin
  Result := TVorfahrenAusgabeModel.GenerationsAktion(AKek, ABasis, AGrenze,
    AGeneration);
end;

class function TVorfahrenAusgabeModel.NeueNamensgruppe(const AName: string;
  var ALetzterName: string): Boolean;
begin
  Result := AName <> ALetzterName;
  if Result then ALetzterName := AName;
end;

function VorfahrenNeueNamensgruppe(const AName: string;
  var ALetzterName: string): Boolean;
begin
  Result := TVorfahrenAusgabeModel.NeueNamensgruppe(AName, ALetzterName);
end;

procedure PruefeFamilienAuswahl(AArt: TFamilienVerknuepfung;
  ABezug, ANummer: Integer);
begin
  TFamilienVerknuepfungModel.PruefeAuswahl(AArt, ABezug, ANummer);
end;

function LeseFamilienElternfeld(AArt: TFamilienVerknuepfung;
  const AGeschlecht: string): string;
begin
  Result := TFamilienVerknuepfungModel.Elternfeld(AArt, AGeschlecht);
end;

function WaehleFamilienElternfeld(AArt: TFamilienVerknuepfung;
  ABezug, ANummer, AVater, AMutter: Integer;
  const AElternfeld: string): string;
begin
  Result := TFamilienVerknuepfungModel.WaehleElternfeld(AArt, ABezug,
    ANummer, AVater, AMutter, AElternfeld);
end;

function PruefeFamilienKreis(AElternteil, AKind: Integer;
  AElternAbfrage: TElternAbfrage): Boolean;
begin
  Result := TFamilienVerknuepfungModel.FuehrtZuKreis(AElternteil, AKind,
    AElternAbfrage);
end;

function StandardFamilienVerknuepfungRegeln: TFamilienVerknuepfungRegeln;
begin
  Result.PruefeAuswahl := PruefeFamilienAuswahl;
  Result.Elternfeld := LeseFamilienElternfeld;
  Result.WaehleElternfeld := WaehleFamilienElternfeld;
  Result.FuehrtZuKreis := PruefeFamilienKreis;
end;

function IndexjahrDerFamiliennummerierung(const AGeburtsjahr,
  ATaufjahr: string): string;
begin
  Result := TFamilienNummerierung.Indexjahr(AGeburtsjahr, ATaufjahr);
end;

function ErzeugeFamiliennummerierungsRegeln(
  ANummerierung: TFamilienNummerierung): TFamiliennummerierungsRegeln;
begin
  Result.Beginne := ANummerierung.Beginne;
  Result.NaechsteNummer := ANummerierung.NaechsteNummer;
  Result.Indexjahr := IndexjahrDerFamiliennummerierung;
end;

function ErzeugeVorfahrenlaufRegeln(
  ALauf: TVorfahrenlaufModel): TVorfahrenlaufRegeln;
begin
  Result.InnerhalbGrenze := ALauf.InnerhalbGrenze;
  Result.MerkeElternteil := ALauf.MerkeElternteil;
  Result.Weiter := ALauf.Weiter;
  Result.Generation := ALauf.Generation;
  Result.PersonenAnzahl := ALauf.PersonenAnzahl;
end;

function ErzeugeSpitzVorfahrenlaufRegeln(
  ALauf: TSpitzVorfahrenlaufModel): TSpitzVorfahrenlaufRegeln;
begin
  Result.Laufnummer := ALauf.LeseLaufnummer;
  Result.Personen := ALauf.LesePersonen;
  Result.Generation := ALauf.LeseGeneration;
  Result.Suchindex := ALauf.LeseSuchindex;
  Result.BeginneZeile := ALauf.BeginneZeile;
  Result.ReserviereElternteil := ALauf.ReserviereElternteil;
  Result.MerkeElternteil := ALauf.MerkeElternteil;
  Result.NeueHoechsteGeneration := ALauf.NeueHoechsteGeneration;
end;

function TSpitzVorfahrenlaufModel.BeginneZeile(AKekr: Double): Boolean;
begin
  Inc(FSuchindex);
  if not (Trunc(AKekr * 2.0) < Trunc(Exp(Ln(2) * (FGeneration + 1)))) then
    Inc(FGeneration);
  Result := FGeneration <= FGrenze;
end;

function TSpitzVorfahrenlaufModel.ReserviereElternteil(ANummer: Integer): Boolean;
begin
  Result := (ANummer > 0) and (Pos(Zahl6(ANummer), FNummern) = 0);
  if Result then Inc(FLaufnummer);
end;

procedure TSpitzVorfahrenlaufModel.MerkeElternteil(ANummer: Integer);
begin
  Inc(FPersonen);
  FNummern := FNummern + Zahl6(ANummer) + '*';
end;

function TSpitzVorfahrenlaufModel.NeueHoechsteGeneration: Boolean;
begin
  Result := FGeneration > FHoechsteGeneration;
  if Result then FHoechsteGeneration := FGeneration;
end;

function TSpitzVorfahrenlaufModel.LeseLaufnummer: Integer;
begin
  Result := FLaufnummer;
end;

function TSpitzVorfahrenlaufModel.LesePersonen: Integer;
begin
  Result := FPersonen;
end;

function TSpitzVorfahrenlaufModel.LeseSuchindex: Integer;
begin
  Result := FSuchindex;
end;

function TSpitzVorfahrenlaufModel.LeseGeneration: Integer;
begin
  Result := FGeneration;
end;

class function TAdoptionsAuswahlModel.IstArtZulaessig(const AArt: string): Boolean;
begin
  Result := (AArt = AdoptionArtVater) or (AArt = AdoptionArtMutter) or
    (AArt = AdoptionArtBeide);
end;

class function TAdoptionsAuswahlModel.WartetAufVater(
  const AZustand: TAdoptionsAuswahlZustand): Boolean;
begin
  Result := (AZustand.Art = AdoptionArtBeide) and (AZustand.Vater = 0);
end;

procedure SetzeAdoptionswerte(const AArt: string;
  AVater, ANummer: Integer; ASetzen: TAdoptionswertSetzen);
begin
  if AArt = AdoptionArtVater then ASetzen(afVater, ANummer);
  if AArt = AdoptionArtMutter then ASetzen(afMutter, ANummer);
  if AArt = AdoptionArtBeide then
  begin
    ASetzen(afVater, AVater);
    ASetzen(afMutter, ANummer);
  end;
end;

class procedure TAdoptionsAuswahlModel.BeendeAuswahl(
  var AZustand: TAdoptionsAuswahlZustand);
begin
  AZustand.Art := '';
  AZustand.Vater := 0;
end;

procedure TFamilienNummerierung.Beginne(AGruppe: Integer);
begin
  FGruppe := AGruppe;
  FAnzahl := 0;
end;

function TFamilienNummerierung.NaechsteNummer(AGruppe: Integer): string;
begin
  if AGruppe = FGruppe then
    Inc(FAnzahl)
  else
  begin
    FGruppe := AGruppe;
    FAnzahl := 1;
  end;
  Result := RightStr('00' + IntToStr(FAnzahl), 2);
end;

class function TFamilienNummerierung.Indexjahr(
  const AGeburtsjahr, ATaufjahr: string): string;
begin
  Result := AGeburtsjahr;
  if ATaufjahr > AGeburtsjahr then
    Result := ATaufjahr;
end;

procedure TVerwandtschaftsKette.FuegeHinzu(ANummer: Integer;
  ADuplikatePruefen: Boolean);
var
  Nummer: string;
begin
  Nummer := AHNHelpers.Zahl6(ANummer) + '*';
  if not ADuplikatePruefen or (Pos(Nummer, FWert) = 0) then
    FWert := FWert + Nummer;
end;

constructor TVorfahrenlaufModel.Create(ABasis, AGrenze, AStartnummer: Integer);
begin
  inherited Create;
  FBasis := ABasis;
  FGrenze := AGrenze;
  FNummern := AHNHelpers.Zahl6(AStartnummer) + '*';
end;

procedure TVorfahrenlaufModel.MerkeElternteil(ANummer: Integer);
var
  Nummer: string;
begin
  Nummer := AHNHelpers.Zahl6(ANummer) + '*';
  if Pos(Nummer, FNummern) = 0 then FNummern := FNummern + Nummer;
  Inc(FElternAnzahl);
end;

function TVorfahrenlaufModel.InnerhalbGrenze(AKek: Extended): Boolean;
begin
  Result := Exp(FGrenze * Ln(2)) > Round(AKek / FBasis);
end;

function TVorfahrenlaufModel.Weiter(AKek: Extended): Boolean;
begin
  Result := True;
  if Exp(FZaehler * Ln(2)) < Round(AKek / FBasis) then Exit;
  if FElternAnzahl <> 0 then
  begin
    Inc(FZaehler);
    FElternAnzahl := 0;
  end
  else
    Result := False;
end;

function TVorfahrenlaufModel.Generation(AKek: Extended): Integer;
var
  Grenze: Extended;
begin
  Result := 0;
  Grenze := FBasis * 2.0;
  while AKek >= Grenze do
  begin
    Inc(Result);
    Grenze := Grenze * 2;
  end;
end;

function TVorfahrenlaufModel.PersonenAnzahl: Integer;
begin
  Result := Round(Length(FNummern) / 7);
end;

procedure TElterngeschwisterModel.FuegeHinzu(ANummer, AAusgeschlossen: Integer;
  const AGeschlecht: string; ADuplikatePruefen: Boolean);
var
  Schluessel, Geschlecht: string;
begin
  if ANummer = AAusgeschlossen then Exit;
  Geschlecht := UpperCase(AGeschlecht);
  if (Geschlecht <> 'M') and (Geschlecht <> 'W') then Exit;
  Schluessel := Zahl6(ANummer) + '*';
  if Geschlecht = 'M' then
  begin
    if not ADuplikatePruefen or (Pos(Schluessel, FMaenner) = 0) then
      FMaenner := FMaenner + Schluessel;
  end
  else if not ADuplikatePruefen or (Pos(Schluessel, FFrauen) = 0) then
    FFrauen := FFrauen + Schluessel;
end;

class procedure TPlausibilitaetsModel.PruefeGrunddaten(ANummer: Integer;
  const ADaten: TPlausibilitaetsGrunddaten; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  if Pos('/', ADaten.Name) > 0 then
    AAnzahl := AZeile(ANummer, '/ in Name');
  if Pos(',', ADaten.Name) > 0 then
    AAnzahl := AZeile(ANummer, ', in Name');
  if Pos('/', ADaten.Vornamen) > 0 then
    AAnzahl := AZeile(ANummer, '/ in Vorname');
  if Pos(',', ADaten.Vornamen) > 0 then
    AAnzahl := AZeile(ANummer, ', in Vorname');
  if Pos(',', ADaten.Geburtsort) > 0 then
    AAnzahl := AZeile(ANummer, ', in Geburtsort');
  if Pos(',', ADaten.Taufort) > 0 then
    AAnzahl := AZeile(ANummer, ', in Taufort');
  if Pos(',', ADaten.Sterbeort) > 0 then
    AAnzahl := AZeile(ANummer, ', in Sterbeort');
  if Pos(',', ADaten.Bestattungsort) > 0 then
    AAnzahl := AZeile(ANummer, ', in Bestattungsort');
  if Pos(UpperCase(ADaten.Geschlecht), 'MWX') = 0 then
    AAnzahl := AZeile(ANummer, 'Geschlecht fehlend oder falsch');
  if (Trim(ADaten.Rufname) <> '') and
     (Pos(Trim(ADaten.Rufname), ADaten.Vornamen) = 0) then
    AAnzahl := AZeile(ANummer, 'Rufname nicht in Vornamen enthalten');
end;

class procedure TPlausibilitaetsModel.PruefeElterngeburt(ANummer, AKindjahr: Integer;
  AVater: Boolean; const AElternjahr: string; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  if (Trim(AElternjahr) <> '') and (AKindjahr <= StrToInt(Trim(AElternjahr))) then
    if AVater then
      AAnzahl := AZeile(ANummer, 'Kind vor Vater geboren')
    else
      AAnzahl := AZeile(ANummer, 'Kind vor Mutter geboren');
end;

class function TPlausibilitaetsModel.Monatszahl(const AJahr, AMonat: string): Integer;
begin
  Result := StrToInt(Trim(AJahr)) * 12 + StrToInt(Trim(AMonat));
end;

class procedure TPlausibilitaetsModel.PruefeElternsterbemonat(ANummer,
  AKindmonate, AElternmonate: Integer; AVater: Boolean; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  if AVater then
  begin
    if AKindmonate - AElternmonate > 9 then
      AAnzahl := AZeile(ANummer, 'Vater bei Geb.d.Kindes > 9 Mon.tot');
  end
  else if AKindmonate - AElternmonate > 0 then
    AAnzahl := AZeile(ANummer, 'Mutter bei Geb.d.Kindes tot');
end;

class procedure TPlausibilitaetsModel.PruefeElternsterbejahr(ANummer,
  AElternjahr: Integer; AVater: Boolean; const AKindjahr: string;
  var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  if StrToInt(Trim(AKindjahr)) - AElternjahr - 1 >= 0 then
    if AVater then
      AAnzahl := AZeile(ANummer, 'Vater bei Geb.d.Kindes >= 1 J. tot ?')
    else
      AAnzahl := AZeile(ANummer, 'Mutter bei Geb.d.Kindes tot ?');
end;

class procedure TPlausibilitaetsModel.PruefePartnergeschlecht(ANummer: Integer;
  const AGeschlecht, APartnergeschlecht: string; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  if UmlautObercase(AGeschlecht) = UmlautObercase(APartnergeschlecht) then
    AAnzahl := AZeile(ANummer, 'Warnung: EP gleichgeschlechtlich');
end;

class procedure TPlausibilitaetsModel.PruefeEhe(ANummer: Integer;
  const ADaten: TPlausibilitaetsEhe; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
const
  Ereignis: array[0..2] of string = ('k.Heirats', 'st.Heirats', 'Scheidungs');
  Lebensbeginn: array[0..1] of string = ('Geburts', 'Tauf');
  Lebensende: array[0..1] of string = ('Sterbe', 'Bestatt.');
var
  Jahre: array[0..2] of string;
  Beginn, Ende: array[0..1] of string;
  I, J: Integer;
begin
  if Pos(',', ADaten.Heiratsort) > 0 then
    AAnzahl := AZeile(ANummer, ', in k.Heiratsort');
  if Pos(',', ADaten.Standesamtsort) > 0 then
    AAnzahl := AZeile(ANummer, ', in s.Heiratsort');
  if Pos(',', ADaten.Scheidungsort) > 0 then
    AAnzahl := AZeile(ANummer, ', in Scheidungsort');
  Jahre[0] := ADaten.Heiratsjahr;
  Jahre[1] := ADaten.Standesamtsjahr;
  Jahre[2] := ADaten.Scheidungsjahr;
  Beginn[0] := ADaten.Geburtsjahr;
  Beginn[1] := ADaten.Taufjahr;
  Ende[0] := ADaten.Sterbejahr;
  Ende[1] := ADaten.Bestattungsjahr;
  for I := 0 to 1 do
    for J := 0 to 2 do
      if (Trim(Beginn[I]) <> '') and (Trim(Jahre[J]) <> '') and
         (StrToInt(Trim(Jahre[J])) - StrToInt(Trim(Beginn[I])) <= 11) then
        AAnzahl := AZeile(ANummer, Lebensbeginn[I] + '-/' + Ereignis[J] +
          '-Daten ' + #252 + 'berpr' + #252 + 'fen');
  for I := 0 to 1 do
    for J := 0 to 2 do
      if (Trim(Ende[I]) <> '') and (Trim(Jahre[J]) <> '') and
         (StrToInt(Trim(Ende[I])) - StrToInt(Trim(Jahre[J])) < 0) then
        AAnzahl := AZeile(ANummer, Ereignis[J] + '-/' + Lebensende[I] +
          '-Daten ' + #252 + 'berpr' + #252 + 'fen');
end;

class procedure TPlausibilitaetsModel.PruefeElternteil(ANummer: Integer;
  AVater: Boolean; const ADaten: TPlausibilitaetsElternteil;
  var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger);
var
  Bezeichnung, Geschlechtsbezeichnung, ErwartetesGeschlecht: string;
begin
  if ADaten.Verweis <= 0 then Exit;
  if AVater then
  begin
    Bezeichnung := 'Vater';
    Geschlechtsbezeichnung := 'des Vaters';
    ErwartetesGeschlecht := 'M';
  end
  else
  begin
    Bezeichnung := 'Mutter';
    Geschlechtsbezeichnung := 'der Mutter';
    ErwartetesGeschlecht := 'W';
  end;
  if ADaten.Verweis = ANummer then
    AAnzahl := AZeile(ADaten.Nummer, Bezeichnung + ' identisch mit Kind');
  if UpperCase(ADaten.Geschlecht) <> ErwartetesGeschlecht then
    AAnzahl := AZeile(ANummer, 'Geschlecht ' + Geschlechtsbezeichnung + ' [ = ' +
      IntToStr(ADaten.Nummer) + '] fehlend oder falsch');
end;

class procedure TPlausibilitaetsModel.PruefeLebensdaten(ANummer: Integer;
  const ADaten: TPlausibilitaetsLebensdaten; var AAnzahl: Integer;
  AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  if (UpperCase(ADaten.Lebt) = 'J') and
     ((Trim(ADaten.Sterbejahr) <> '') or (Trim(ADaten.Sterbeort) <> '') or
      (Trim(ADaten.Bestattungsjahr) <> '') or
      (Trim(ADaten.Bestattungsort) <> '')) then
    AAnzahl := AZeile(ANummer,
      'lebt ? ; Sterbe-/Begr.-Daten ' + #252 + 'berpr' + #252 + 'fen');
  if (Trim(ADaten.Geburtsjahr) <> '') and (Trim(ADaten.Sterbejahr) <> '') and
     (ADaten.Geburtsjahr > ADaten.Sterbejahr) then
    AAnzahl := AZeile(ANummer, 'Geburts-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen');
  if (Trim(ADaten.Geburtsjahr) <> '') and (Trim(ADaten.Bestattungsjahr) <> '') and
     (ADaten.Geburtsjahr > ADaten.Bestattungsjahr) then
    AAnzahl := AZeile(ANummer, 'Geburts-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen');
  if (Trim(ADaten.Taufjahr) <> '') and (Trim(ADaten.Sterbejahr) <> '') and
     (ADaten.Taufjahr > ADaten.Sterbejahr) then
    AAnzahl := AZeile(ANummer, 'Tauf-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen');
  if (Trim(ADaten.Taufjahr) <> '') and (Trim(ADaten.Bestattungsjahr) <> '') and
     (ADaten.Taufjahr > ADaten.Bestattungsjahr) then
    AAnzahl := AZeile(ANummer, 'Tauf-/Bestatt.-Daten ' + #252 + 'berpr' + #252 + 'fen');
  if (Trim(ADaten.Geburtsjahr) <> '') and (Trim(ADaten.Sterbejahr) <> '') and
     (StrToInt(Trim(ADaten.Sterbejahr)) -
      StrToInt(Trim(ADaten.Geburtsjahr)) > 110) then
    AAnzahl := AZeile(ANummer, 'Geburts-/Sterbedaten ' + #252 + 'berpr' + #252 + 'fen (Alter)');
  if (Trim(ADaten.Sterbejahr) <> '') and (Trim(ADaten.Bestattungsjahr) <> '') then
  begin
    try
      if StrToDate(ADaten.Bestattungstag + '.' + ADaten.Bestattungsmonat + '.' +
          ADaten.Bestattungsjahr) -
         StrToDate(ADaten.Sterbetag + '.' + ADaten.Sterbemonat + '.' +
          ADaten.Sterbejahr) < 0 then
        AAnzahl := AZeile(ANummer,
          'Sterbe-/Bestattungsdaten ' + #252 + 'berpr' + #252 + 'fen');
    except
    end;
  end;
end;

procedure TFamilienAuswahlModel.Leeren;
begin
  FArt := fvKeine;
  FBezug := 0;
end;

class function TFamilienVerknuepfungModel.FuehrtZuKreis(AElternteil,
  AKind: Integer; AElternAbfrage: TElternAbfrage): Boolean;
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
      if AElternAbfrage(Aktuell, Vater, Mutter) then
      begin
        if Vater > 0 then Offen.Add(Pointer(Vater));
        if Mutter > 0 then Offen.Add(Pointer(Mutter));
      end;
    end;
  finally
    Besucht.Free;
    Offen.Free;
  end;
end;

class procedure TFamilienVerknuepfungModel.PruefeAuswahl(
  AArt: TFamilienVerknuepfung; ABezug, ANummer: Integer);
begin
  if (AArt = fvKeine) or (ABezug <= 0) or (ANummer <= 0) or
     (ABezug = ANummer) then
    raise Exception.Create('Bitte eine andere vorhandene Person auswaehlen.');
end;

class function TFamilienVerknuepfungModel.Elternfeld(
  AArt: TFamilienVerknuepfung; const AGeschlecht: string): string;
var
  Geschlecht: string;
begin
  Geschlecht := UpperCase(Trim(AGeschlecht));
  if AArt = fvVater then Result := 'Vater'
  else if AArt = fvMutter then Result := 'Mutter'
  else if Geschlecht = 'M' then Result := 'Vater'
  else if Geschlecht = 'W' then Result := 'Mutter'
  else Result := '';
  if (AArt = fvKind) and (Geschlecht <> 'M') and (Geschlecht <> 'W') and
     (Geschlecht <> 'D') then
    raise Exception.Create('Fuer die Beziehung Kind muss das Geschlecht der Bezugsperson bekannt sein.');
end;

class function TFamilienVerknuepfungModel.WaehleElternfeld(
  AArt: TFamilienVerknuepfung; ABezug, ANummer, AVater, AMutter: Integer;
  const AElternfeld: string): string;
var
  Belegt, Anderer, Ziel: Integer;
begin
  Result := AElternfeld;
  if (AArt = fvKind) and (Result = '') then
  begin
    if (AMutter = ABezug) or (AVater = ABezug) then
      raise Exception.Create('Diese Person ist bereits als Bezugsperson eingetragen.');
    if AMutter <= 0 then Result := 'Mutter' else Result := 'Vater';
  end;
  if Result = 'Vater' then
  begin
    Belegt := AVater;
    Anderer := AMutter;
  end
  else
  begin
    Belegt := AMutter;
    Anderer := AVater;
  end;
  if Belegt > 0 then
    raise Exception.Create('Die Elternstelle ist bereits belegt und wird nicht ueberschrieben.');
  if AArt = fvKind then Ziel := ABezug else Ziel := ANummer;
  if Anderer = Ziel then
    raise Exception.Create('Diese Person ist bereits als anderer Elternteil eingetragen.');
end;

procedure TKindSammlung.Sammle(const APrimaer, AZusatz, AAdoptiv: TPersonenKinder;
  APerson: Integer; const AGeschlecht: string);
var
  I: Integer;
begin
  for I := 0 to High(APrimaer) do FuegePrimaerHinzu(APrimaer[I], AGeschlecht);
  for I := 0 to High(AZusatz) do FuegeZusatzHinzu(AZusatz[I], APerson);
  for I := 0 to High(AAdoptiv) do FuegeAdoptivHinzu(AAdoptiv[I]);
end;

function TKindSammlung.Finde(ANummer: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  if ANummer <= 0 then Exit;
  for I := 0 to High(FEintraege) do
    if FEintraege[I].Daten.Nummer = ANummer then
    begin
      Result := I;
      Exit;
    end;
end;

procedure TKindSammlung.Anhaengen(const AKind: TPersonenKindDaten;
  ABeziehungen: TKindBeziehungen; AHerkunft: TKindHerkunft;
  APartnerNummer: Integer);
var
  I: Integer;
begin
  I := Length(FEintraege);
  if (I = 1) and (FEintraege[0].Daten.Nummer <= 0) then
    I := 0
  else
    SetLength(FEintraege, I + 1);
  FEintraege[I].Daten := AKind;
  FEintraege[I].Beziehungen := ABeziehungen;
  FEintraege[I].Herkunft := AHerkunft;
  FEintraege[I].PartnerNummer := APartnerNummer;
end;

procedure TKindSammlung.FuegePrimaerHinzu(const AKind: TPersonenKindDaten;
  const AGeschlecht: string);
var
  Partner: Integer;
begin
  Partner := 0;
  if AGeschlecht = 'M' then Partner := AKind.Mutter
  else if AGeschlecht = 'W' then Partner := AKind.Vater;
  Anhaengen(AKind, [kbBiologisch], khPrimaer, Partner);
end;

procedure TKindSammlung.FuegeZusatzHinzu(const AKind: TPersonenKindDaten;
  APerson: Integer);
var
  Partner: Integer;
begin
  if Finde(AKind.Nummer) >= 0 then Exit;
  if AKind.Mutter = APerson then Partner := AKind.Vater
  else Partner := AKind.Mutter;
  Anhaengen(AKind, [kbBiologisch], khZusatz, Partner);
  FZusatzKinder := True;
end;

procedure TKindSammlung.FuegeAdoptivHinzu(const AKind: TPersonenKindDaten);
var
  I: Integer;
begin
  I := Finde(AKind.Nummer);
  if I < 0 then
    Anhaengen(AKind, [kbAdoptiert], khAdoptiv, 0)
  else
    FEintraege[I].Beziehungen := FEintraege[I].Beziehungen + [kbAdoptiert];
  FHatAdoptiv := True;
end;

function TKindSammlung.Eintraege: TKindEintraege;
begin
  Result := Copy(FEintraege, 0, Length(FEintraege));
end;

procedure TElternModel.SetzeDaten(const ADaten: TPersonenElternDaten);
begin
  FDaten := ADaten;
end;

function TElternModel.NeutraleEltern: Boolean;
begin
  Result := SindNeutraleEltern(FDaten);
end;

class function TElternModel.SindNeutraleEltern(
  const ADaten: TPersonenElternDaten): Boolean;
begin
  Result :=
    (ADaten.Vater.Gefunden and
      (UpperCase(Trim(ADaten.Vater.Geschlecht)) = 'D')) or
    (ADaten.Mutter.Gefunden and
      (UpperCase(Trim(ADaten.Mutter.Geschlecht)) = 'D'));
end;

class function TFamilienMenueModel.Berechne(
  const AEingabe: TFamilienMenueEingabe): TFamilienMenueZustand;
var
  HatPerson, VaterFrei, MutterFrei, KindMoeglich: Boolean;
  Geschlecht: string;
begin
  HatPerson := AEingabe.DatensatzAktiv and
    (AEingabe.PersonNummer > 0) and not AEingabe.PersonenEntwurfAktiv;
  VaterFrei := HatPerson and (AEingabe.VaterNummer <= 0);
  MutterFrei := HatPerson and (AEingabe.MutterNummer <= 0);
  Geschlecht := UpperCase(Trim(AEingabe.Geschlecht));
  KindMoeglich := (Geschlecht = 'M') or (Geschlecht = 'W') or
    (Geschlecht = 'D');

  Result.NeuAllgemein := not AEingabe.PersonenEntwurfAktiv;
  Result.NeuVater := HatPerson and VaterFrei;
  Result.NeuMutter := HatPerson and MutterFrei;
  Result.NeuKind := HatPerson and KindMoeglich;
  Result.NeuPartner := HatPerson;
  Result.NeuGeschwister := HatPerson and (not VaterFrei or not MutterFrei);
  Result.Verbinden := HatPerson;
  Result.VerbindenVater := Result.NeuVater;
  Result.VerbindenMutter := Result.NeuMutter;
  Result.VerbindenKind := Result.NeuKind;
  Result.VerbindenPartner := HatPerson;
  Result.VaterEntfernen := HatPerson and not VaterFrei;
  Result.MutterEntfernen := HatPerson and not MutterFrei;
  Result.KindEntfernen := HatPerson and AEingabe.KindSprungziel and
    not AEingabe.KindAdoptiert;
  Result.PartnerEntfernen := HatPerson and AEingabe.VerbindungsSprungziel;
end;

procedure TFamilienAktionenModel.Leeren;
begin
  SetLength(FAktionen, 0);
end;

procedure TFamilienAktionenModel.FuegeHinzu(ABezug, AZiel: Integer;
  AArt: TFamilienMenueArt; const APraefix, AName: string;
  ATrennen: Boolean);
var
  I, AnzahlAktionen: Integer;
begin
  if AZiel <= 0 then
    Exit;
  for I := 0 to High(FAktionen) do
    if (FAktionen[I].Ziel = AZiel) and (FAktionen[I].Art = AArt) and
       (FAktionen[I].Trennen = ATrennen) then
      Exit;
  AnzahlAktionen := Length(FAktionen);
  SetLength(FAktionen, AnzahlAktionen + 1);
  FAktionen[AnzahlAktionen].Bezug := ABezug;
  FAktionen[AnzahlAktionen].Ziel := AZiel;
  FAktionen[AnzahlAktionen].Art := AArt;
  FAktionen[AnzahlAktionen].Trennen := ATrennen;
  FAktionen[AnzahlAktionen].Praefix := APraefix;
  FAktionen[AnzahlAktionen].Name := AName;
end;

procedure TFamilienAktionenModel.Paar(ABezug, AZiel: Integer;
  AArt: TFamilienMenueArt; const APraefix, AName: string;
  ATrennbar: Boolean);
begin
  if ATrennbar then
    FuegeHinzu(ABezug, AZiel, AArt, APraefix, AName, True);
  FuegeHinzu(ABezug, AZiel, AArt, APraefix, AName, False);
end;

function TFamilienAktionenModel.Anzahl: Integer;
begin
  Result := Length(FAktionen);
end;

function TFamilienAktionenModel.Aktion(
  AIndex: Integer): TFamilienMenueAktion;
begin
  if (AIndex < 0) or (AIndex >= Length(FAktionen)) then
    raise ERangeError.Create('Familienmenue-Aktion ausserhalb der Liste');
  Result := FAktionen[AIndex];
end;

procedure TErgebnislistenModel.Leeren;
begin
  SetLength(FZeilen, 0);
end;

function TErgebnislistenModel.FuegeBeziehungHinzu(ANummer: Integer;
  const AName, AVornamen: string): Integer;
begin
  Result := Length(FZeilen);
  SetLength(FZeilen, Result + 1);
  FZeilen[Result].Art := ezaBeziehung;
  FZeilen[Result].Nummer := ANummer;
  FZeilen[Result].Name := AName;
  FZeilen[Result].Vornamen := AVornamen;
end;

function TErgebnislistenModel.FuegePlausibilitaetHinzu(ANummer: Integer;
  const AMeldung: string): Integer;
begin
  Result := Length(FZeilen);
  SetLength(FZeilen, Result + 1);
  FZeilen[Result].Art := ezaPlausibilitaet;
  FZeilen[Result].Nummer := ANummer;
  FZeilen[Result].Meldung := AMeldung;
end;

function TErgebnislistenModel.Zeile(AIndex: Integer): TErgebniszeile;
begin
  if (AIndex < 0) or (AIndex >= Length(FZeilen)) then
    raise ERangeError.Create('Ergebniszeile ausserhalb der Liste');
  Result := FZeilen[AIndex];
end;

procedure TOrtEingabeModel.Merken(AQuelle: TObject; const AWert: string;
  APerson, APartner: Integer);
begin
  FQuelle := AQuelle;
  FWert := AWert;
  FPerson := APerson;
  FPartner := APartner;
end;

procedure TOrtEingabeModel.Vergessen(AQuelle: TObject);
begin
  if FQuelle = AQuelle then FQuelle := nil;
end;

function TOrtEingabeModel.GleicheEingabe(AQuelle: TObject;
  APerson, APartner: Integer): Boolean;
begin
  Result := (FQuelle = AQuelle) and (FPerson = APerson) and
    (FPartner = APartner);
end;

function TOrtEingabeModel.Abschliessen(AQuelle: TObject; const AWert: string;
  APerson, APartner: Integer; APartnerPruefen: Boolean): Boolean;
begin
  Result := (FQuelle <> AQuelle) or (FPerson <> APerson) or
    (APartnerPruefen and (FPartner <> APartner)) or (FWert = AWert);
  FQuelle := nil;
end;

class function TAHNWinModel.PersonenAlter(gebtag, gebmonat, gebjahr: string;
  stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string): string;
begin
  Result := AHNHelpers.AltersText(gebtag, gebmonat, gebjahr,
    stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag);
end;

class function TAHNWinModel.WochentagName(
  const ADatum: AnsiString): AnsiString;
begin
  Result := AHNHelpers.WochentagName(ADatum);
end;

end.
