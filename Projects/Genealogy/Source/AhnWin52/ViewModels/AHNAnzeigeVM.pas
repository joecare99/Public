unit AHNAnzeigeVM;

{ Portierter Ausschnitt der Referenz-ViewModels/AHNAnzeigeVM.pas.
  Die Zeilenaufbereitung fuer Verbindungs- und Kinderlisten entspricht der
  Delphi-Referenz; Eingabetypen sind die konfigurierten Datensaetze des
  IGenealogyDataModule-Adapters (dokumentierte Abweichung wegen DBParadox). }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils, AHNDatenmodul, AHNPersonenDaten, AHNWinModel;

type
  TBeziehungsListeViewModel = class
  private
    FPersonen: TBeziehungsPersonenModel;
    FDarstellen: TBeziehungsPersonDarstellen;
    FAnzahl: Integer;
  public
    constructor Create(ADarstellen: TBeziehungsPersonDarstellen);
    destructor Destroy; override;
    procedure EmpfangePerson(ANummer: Integer;
      const AName, AVornamen: string);
    property Anzahl: Integer read FAnzahl;
  end;

  TAnzeigeVerbindungszeile = record
    Nummer: LongInt;
    Spalte: array[0..5] of string;
  end;
  TAnzeigeVerbindungszeilen = array of TAnzeigeVerbindungszeile;

  TAnzeigeKinderzeile = record
    Nummer: LongInt;
    Spalte: array[0..5] of string;
  end;
  TAnzeigeKinderzeilen = array of TAnzeigeKinderzeile;

  TAnzeigeViewModel = class
  public
    class function VerbindungenText(ANAnzahl: Integer): string; static;
    class function VerbindungsKennung(const AVerbind: string): string; static;
    class function GeburtsMarker(const AGebjahr, ATaufjahr: string): string; static;
    class function TodesMarker(const ASttag, ASmonat, ASjahr,
      ABegtag, ABegmonat, ABegjahr: string): string; static;
    class function Verbindungszeilen(
      const ADaten: TConfiguredPartnerships): TAnzeigeVerbindungszeilen; static;
    class function Kinderzeile(const AKind: TConfiguredChild;
      const AVerbindung: string): TAnzeigeKinderzeile; static;
    class function Kinderzeilen(const AChildren: TConfiguredChildren;
      const APartner: TConfiguredPartnerships): TAnzeigeKinderzeilen; static;
    class function PartnersucheZeile(const ADaten: TPartnersucheDaten):
      TVerwandtenRasterzeile; static;
  end;

implementation

uses
  GenealogyRomanNumber, AHNPersonenBezeichnung;

constructor TBeziehungsListeViewModel.Create(
  ADarstellen: TBeziehungsPersonDarstellen);
begin
  inherited Create;
  FPersonen := TBeziehungsPersonenModel.Create;
  FDarstellen := ADarstellen;
  FAnzahl := 0;
end;

destructor TBeziehungsListeViewModel.Destroy;
begin
  FPersonen.Free;
  inherited Destroy;
end;

procedure TBeziehungsListeViewModel.EmpfangePerson(ANummer: Integer;
  const AName, AVornamen: string);
begin
  if FPersonen.MerkePerson(ANummer) then
    FAnzahl := FDarstellen(ANummer, AName, AVornamen);
end;

class function TAnzeigeViewModel.VerbindungenText(ANAnzahl: Integer): string;
begin
  if ANAnzahl = 0 then
    Result := 'Keine Verbindung'
  else if ANAnzahl = 1 then
    Result := '1 Verbindung'
  else
    Result := IntToStr(ANAnzahl) + ' Verbindungen';
end;

class function TAnzeigeViewModel.VerbindungsKennung(
  const AVerbind: string): string;
begin
  if Pos('Ehes', AVerbind) > 0 then
    Result := 'oo'
  else
    Result := 'o-o';
end;

class function TAnzeigeViewModel.GeburtsMarker(const AGebjahr,
  ATaufjahr: string): string;
begin
  if Trim(AGebjahr) <> '' then
    Result := '* ' + AGebjahr
  else if Trim(ATaufjahr) <> '' then
    Result := '~ ' + ATaufjahr
  else
    Result := '';
end;

class function TAnzeigeViewModel.TodesMarker(const ASttag, ASmonat, ASjahr,
  ABegtag, ABegmonat, ABegjahr: string): string;
begin
  if Trim(ASttag + ' ' + ASmonat + ' ' + ASjahr) <> '' then
    Result := ASjahr + '+ '
  else if Trim(ABegtag + ' ' + ABegmonat + ' ' + ABegjahr) <> '' then
    Result := '# ' + ABegjahr
  else
    Result := '';
end;

class function TAnzeigeViewModel.PartnersucheZeile(
  const ADaten: TPartnersucheDaten): TVerwandtenRasterzeile;
var
  Name, BirthYear, DeathYear, Beruf, Ort, BerufOrt: string;
begin
  Result.Nummer := ADaten.Nummer;
  Result.Spalte[0] := IntToStr(ADaten.Nummer);
  ErzeugePersonenKursbezeichnung(ADaten.Name, ADaten.Vornamen,
    ADaten.Familienname, ADaten.Gebjahr, ADaten.Taufjahr, ADaten.Stjahr,
    ADaten.Begjahr, ADaten.Beruf, ADaten.Lebensort, ADaten.Stort,
    ADaten.Gebort, Name, BirthYear, DeathYear, Beruf, Ort);
  BerufOrt := PersonenBerufOrt(Beruf, Ort);
  Result.Spalte[1] := Name;
  if BerufOrt <> '' then Result.Spalte[1] := Result.Spalte[1] + ' ' + BerufOrt;
  Result.Spalte[2] := Trim(PersonenJahresklammern(BirthYear, DeathYear));
  if Trim(ADaten.SaJahr) <> '' then
    Result.Spalte[3] := 'ooS ' + ADaten.SaJahr
  else if Pos('Ehes', ADaten.Verbindung) > 0 then
    Result.Spalte[3] := 'ooK ' + ADaten.HJahr
  else
    Result.Spalte[3] := 'o-o ' + ADaten.HJahr;
end;

class function TAnzeigeViewModel.Verbindungszeilen(
  const ADaten: TConfiguredPartnerships): TAnzeigeVerbindungszeilen;
var
  I: Integer;
  Kennung, Name, BirthYear, DeathYear, Beruf, Ort, BerufOrt: string;
begin
  Result := nil;
  SetLength(Result, Length(ADaten));
  for I := 0 to High(ADaten) do
  begin
    Result[I].Nummer := ADaten[I].PartnerNumber;
    if ADaten[I].PartnerNumber > 0 then
    begin
      Result[I].Spalte[1] := Format('%6s', [IntToStr(ADaten[I].PartnerNumber)]);
      ErzeugePersonenKursbezeichnung(ADaten[I].Surname,
        ADaten[I].GivenNames, ADaten[I].Familienname,
        ADaten[I].PartnerBirthYear, ADaten[I].PartnerBaptismYear,
        ADaten[I].PartnerDeathYear, ADaten[I].PartnerBurialYear,
        ADaten[I].Beruf, ADaten[I].Lebensort, ADaten[I].Sterbeort,
        ADaten[I].Geburtsort, Name, BirthYear, DeathYear, Beruf, Ort);
      BerufOrt := PersonenBerufOrt(Beruf, Ort);
      Result[I].Spalte[2] := Name;
      if BerufOrt <> '' then
        Result[I].Spalte[2] := Result[I].Spalte[2] + ' ' + BerufOrt;
      Result[I].Spalte[3] := BirthYear;
      Result[I].Spalte[4] := DeathYear;
    end;
    Kennung := VerbindungsKennung(ADaten[I].Kind);
    Result[I].Spalte[5] := Kennung;
    if Trim(ADaten[I].CivilYear) <> '' then
      Result[I].Spalte[5] := Result[I].Spalte[5] + 'S' + ADaten[I].CivilYear;
    if Trim(ADaten[I].Year) <> '' then
      if Kennung = 'oo' then
        Result[I].Spalte[5] := Result[I].Spalte[5] + 'K' + ADaten[I].Year
      else
        Result[I].Spalte[5] := Result[I].Spalte[5] + ' ' + ADaten[I].Year;
  end;
end;

class function TAnzeigeViewModel.Kinderzeile(const AKind: TConfiguredChild;
  const AVerbindung: string): TAnzeigeKinderzeile;
var
  Name, BirthYear, DeathYear, Beruf, Ort, BerufOrt: string;
begin
  Result.Nummer := AKind.Number;
  Result.Spalte[0] := '';
  Result.Spalte[1] := Format('%6s', [IntToStr(AKind.Number)]);
  ErzeugePersonenKursbezeichnung(AKind.Surname, AKind.GivenNames,
    AKind.Familienname, AKind.BirthYear, AKind.BaptismYear, AKind.DeathYear,
    AKind.BurialYear, AKind.Beruf, AKind.Lebensort, AKind.Sterbeort,
    AKind.Geburtsort, Name, BirthYear, DeathYear, Beruf, Ort);
  BerufOrt := PersonenBerufOrt(Beruf, Ort);
  Result.Spalte[2] := Name;
  if BerufOrt <> '' then Result.Spalte[2] := Result.Spalte[2] + ' ' + BerufOrt;
  Result.Spalte[3] := BirthYear;
  Result.Spalte[4] := DeathYear;
  Result.Spalte[5] := AVerbindung;
end;

class function TAnzeigeViewModel.Kinderzeilen(const AChildren: TConfiguredChildren;
  const APartner: TConfiguredPartnerships): TAnzeigeKinderzeilen;
var
  I, J: Integer;
  Verbindung, Roman: string;
begin
  Result := nil;
  SetLength(Result, Length(AChildren));
  for I := 0 to High(AChildren) do
  begin
    Verbindung := '';
    for J := 0 to High(APartner) do
      if (AChildren[I].PartnerNumber > 0) and
         (AChildren[I].PartnerNumber = APartner[J].PartnerNumber) then
      begin
        Roman := '';
        FormatGenealogyRomanNumber(J + 1, Roman);
        Verbindung := '   ' + Roman;
        Break;
      end;
    Result[I] := Kinderzeile(AChildren[I], Verbindung);
    if AChildren[I].IsAdoptive then
      Result[I].Spalte[0] := 'A';
  end;
end;

end.
