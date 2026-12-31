unit AHNWinModel;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHNFamilienVerknuepfungVertrag, AHNPlausibilitaetsVertrag;

type
  TVerwandtenRasterzeile = record
    Nummer: Integer;
    Spalte: array[0..3] of string;
  end;

  TAHNWinModel = class
  public
    class function PasstPartnersucheMann(const ASuche, AName,
      AGeschlecht: string): Boolean; static;
    class function PasstPartnersucheVorname(const ASuche, AVorname: string):
      Boolean; static;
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

  TFamilienNummerierung = class
  private
    FGruppe, FAnzahl: Integer;
  public
    procedure Beginne(AGruppe: Integer);
    function NaechsteNummer(AGruppe: Integer): string;
    class function Indexjahr(const AGeburtsjahr, ATaufjahr: string): string; static;
  end;

  TBeziehungsPersonDarstellen = function(ANummer: Integer;
    const AName, AVornamen: string): Integer of object;
  TBeziehungsPersonenModel = class
  private
    FPersonen: string;
  public
    function MerkePerson(ANummer: Integer): Boolean;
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

function StandardPlausibilitaetsRegeln: TPlausibilitaetsRegeln;
function ErzeugeFamiliennummerierungsRegeln(
  ANummerierung: TFamilienNummerierung): TFamiliennummerierungsRegeln;
function PartnersucheMann(const ASuche, AName, AGeschlecht: string): Boolean;
function PartnersucheVorname(const ASuche, AVorname: string): Boolean;

implementation

uses SysUtils, StrUtils, LazUTF8, AHNHelpers;

class function TAHNWinModel.PasstPartnersucheMann(const ASuche, AName,
  AGeschlecht: string): Boolean;
begin
  Result := PartnersucheMann(ASuche, AName, AGeschlecht);
end;

class function TAHNWinModel.PasstPartnersucheVorname(const ASuche,
  AVorname: string): Boolean;
begin
  Result := PartnersucheVorname(ASuche, AVorname);
end;

function PartnersucheMann(const ASuche, AName, AGeschlecht: string): Boolean;
begin
  Result := (Pos(UpperCase(ASuche), UpperCase(AName)) > 0) and
    (AGeschlecht = 'M');
end;

function PartnersucheVorname(const ASuche, AVorname: string): Boolean;
begin
  Result := Pos(UpperCase(ASuche), UpperCase(AVorname)) > 0;
end;

function IndexjahrDerFamiliennummerierung(const AGeburtsjahr,
  ATaufjahr: string): string;
begin
  Result := TFamilienNummerierung.Indexjahr(AGeburtsjahr, ATaufjahr);
end;

function ErzeugeFamiliennummerierungsRegeln(
  ANummerierung: TFamilienNummerierung): TFamiliennummerierungsRegeln;
begin
  if ANummerierung = nil then
    raise EArgumentNilException.Create('ANummerierung');
  Result.Beginne := @ANummerierung.Beginne;
  Result.NaechsteNummer := @ANummerierung.NaechsteNummer;
  Result.Indexjahr := @IndexjahrDerFamiliennummerierung;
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

function TBeziehungsPersonenModel.MerkePerson(ANummer: Integer): Boolean;
begin
  { Die Referenz prueft historisch per Teilstring, nicht per exakter Nummer. }
  Result := Pos(IntToStr(ANummer), FPersonen) = 0;
  if Result then
    FPersonen := FPersonen + IntToStr(ANummer) + '*';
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
  TPlausibilitaetsModel.PruefeElternteil(ANummer, AVater, ADaten, AAnzahl,
    AZeile);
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
  Result.Grunddaten := @PlausGrunddaten;
  Result.Lebensdaten := @PlausLebensdaten;
  Result.Elternteil := @PlausElternteil;
  Result.Ehe := @PlausEhe;
  Result.Partner := @PlausPartner;
  Result.Elterngeburt := @PlausElterngeburt;
  Result.Monatszahl := @PlausMonatszahl;
  Result.Elternsterbemonat := @PlausElternsterbemonat;
  Result.Elternsterbejahr := @PlausElternsterbejahr;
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

class procedure TPlausibilitaetsModel.PruefeElterngeburt(ANummer,
  AKindjahr: Integer; AVater: Boolean; const AElternjahr: string;
  var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger);
begin
  if (Trim(AElternjahr) <> '') and
     (AKindjahr <= StrToInt(Trim(AElternjahr))) then
    if AVater then
      AAnzahl := AZeile(ANummer, 'Kind vor Vater geboren')
    else
      AAnzahl := AZeile(ANummer, 'Kind vor Mutter geboren');
end;

class function TPlausibilitaetsModel.Monatszahl(const AJahr,
  AMonat: string): Integer;
begin
  Result := StrToInt(Trim(AJahr)) * 12 + StrToInt(Trim(AMonat));
end;

class procedure TPlausibilitaetsModel.PruefeElternsterbemonat(ANummer,
  AKindmonate, AElternmonate: Integer; AVater: Boolean;
  var AAnzahl: Integer; AZeile: TPlausibilitaetszeileEmpfaenger);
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
          string('-Daten überprüfen'));
  for I := 0 to 1 do
    for J := 0 to 2 do
      if (Trim(Ende[I]) <> '') and (Trim(Jahre[J]) <> '') and
         (StrToInt(Trim(Ende[I])) - StrToInt(Trim(Jahre[J])) < 0) then
        AAnzahl := AZeile(ANummer, Ereignis[J] + '-/' + Lebensende[I] +
          string('-Daten überprüfen'));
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
    AAnzahl := AZeile(ANummer, 'Geschlecht ' + Geschlechtsbezeichnung +
      ' [ = ' + IntToStr(ADaten.Nummer) + '] fehlend oder falsch');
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
      'lebt ? ; Sterbe-/Begr.-Daten überprüfen');
  if (Trim(ADaten.Geburtsjahr) <> '') and (Trim(ADaten.Sterbejahr) <> '') and
     (ADaten.Geburtsjahr > ADaten.Sterbejahr) then
    AAnzahl := AZeile(ANummer, 'Geburts-/Sterbedaten überprüfen');
  if (Trim(ADaten.Geburtsjahr) <> '') and
     (Trim(ADaten.Bestattungsjahr) <> '') and
     (ADaten.Geburtsjahr > ADaten.Bestattungsjahr) then
    AAnzahl := AZeile(ANummer, 'Geburts-/Bestatt.-Daten überprüfen');
  if (Trim(ADaten.Taufjahr) <> '') and (Trim(ADaten.Sterbejahr) <> '') and
     (ADaten.Taufjahr > ADaten.Sterbejahr) then
    AAnzahl := AZeile(ANummer, 'Tauf-/Sterbedaten überprüfen');
  if (Trim(ADaten.Taufjahr) <> '') and
     (Trim(ADaten.Bestattungsjahr) <> '') and
     (ADaten.Taufjahr > ADaten.Bestattungsjahr) then
    AAnzahl := AZeile(ANummer, 'Tauf-/Bestatt.-Daten überprüfen');
  if (Trim(ADaten.Geburtsjahr) <> '') and (Trim(ADaten.Sterbejahr) <> '') and
     (StrToInt(Trim(ADaten.Sterbejahr)) -
      StrToInt(Trim(ADaten.Geburtsjahr)) > 110) then
    AAnzahl := AZeile(ANummer,
      'Geburts-/Sterbedaten überprüfen (Alter)');
  if (Trim(ADaten.Sterbejahr) <> '') and
     (Trim(ADaten.Bestattungsjahr) <> '') then
  begin
    try
      if StrToDate(ADaten.Bestattungstag + '.' + ADaten.Bestattungsmonat +
          '.' + ADaten.Bestattungsjahr) -
         StrToDate(ADaten.Sterbetag + '.' + ADaten.Sterbemonat + '.' +
          ADaten.Sterbejahr) < 0 then
        AAnzahl := AZeile(ANummer,
          'Sterbe-/Bestattungsdaten überprüfen');
    except
    end;
  end;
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

end.
