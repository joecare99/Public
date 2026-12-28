unit AHNWinModel;

{$mode objfpc}{$H+}

interface

uses
  AHNFamilienVerknuepfungVertrag;

type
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

implementation

uses SysUtils;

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

end.
