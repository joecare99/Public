unit AHNFaecherModell;

interface

uses AHNFaecherQuelle;

const
  FaecherMaxGenerationen = 8;
  FaecherHalbwinkel = 112;

type
  TFaecherPersonen = array of TFaecherPerson;

function ErmittleFaecher(AQuelle: TFaecherQuelle; AProband,
  AGenerationen: Integer): TFaecherPersonen;
function FaecherRadius(AGeneration, AGenerationen: Integer;
  AProbandRadius, AAussenRadius: Double): Double;
function FaecherWinkel(AGeneration, AIndex: Integer): Double;
function FaecherBogenZeichenwinkel(AMittelwinkel, AAbstand,
  ARadius: Double): Double;
function FaecherName(const APerson: TFaecherPerson): AnsiString;
function FaecherJahre(const APerson: TFaecherPerson;
  AInnersterOderMittlererRing: Boolean): AnsiString;

implementation

uses SysUtils, Math;

function ErmittleFaecher(AQuelle: TFaecherQuelle; AProband,
  AGenerationen: Integer): TFaecherPersonen;
var
  I, Nummer: Integer;
  Person: TFaecherPerson;
begin
  Result := nil;
  if (AQuelle = nil) or (AProband <= 0) or (AGenerationen < 1) or
    (AGenerationen > FaecherMaxGenerationen) then
    raise Exception.Create('Ungueltige Faecherdiagramm-Parameter.');
  SetLength(Result, 1 shl AGenerationen);
  AQuelle.Oeffne;
  for I := 1 to High(Result) do
  begin
    if I = 1 then
      Nummer := AProband
    else if (I mod 2) = 0 then
      Nummer := Result[I div 2].Vater
    else
      Nummer := Result[I div 2].Mutter;
    if Nummer <= 0 then Continue;
    if AQuelle.LesePerson(Nummer, Person) then
      Result[I] := Person
    else if I = 1 then
      raise Exception.Create('Der Proband wurde nicht gefunden.');
  end;
end;

function FaecherRadius(AGeneration, AGenerationen: Integer;
  AProbandRadius, AAussenRadius: Double): Double;
var
  Anteil: Double;
begin
  if (AGenerationen < 2) or (AGenerationen > FaecherMaxGenerationen) or
    (AGeneration < 0) or
    (AGeneration >= AGenerationen) or (AProbandRadius < 0) or
    (AAussenRadius <= AProbandRadius) then
    raise Exception.Create('Ungueltige Faechergeometrie.');
  Anteil := ((1 shl (AGeneration + 1)) - 2) /
    ((1 shl AGenerationen) - 2);
  Result := Sqrt(Sqr(AProbandRadius) +
    Anteil * (Sqr(AAussenRadius) - Sqr(AProbandRadius)));
end;

function FaecherWinkel(AGeneration, AIndex: Integer): Double;
begin
  if (AGeneration < 1) or (AGeneration >= FaecherMaxGenerationen) or
    (AIndex < 0) or (AIndex > (1 shl AGeneration)) then
    raise Exception.Create('Ungueltiger Faecherwinkel.');
  Result := -FaecherHalbwinkel + 2.0 * FaecherHalbwinkel *
    AIndex / (1 shl AGeneration);
end;

function FaecherBogenZeichenwinkel(AMittelwinkel, AAbstand,
  ARadius: Double): Double;
begin
  if ARadius <= 0 then
    raise Exception.Create('Ungueltiger Radius fuer Faechertext.');
  Result := AMittelwinkel + RadToDeg(AAbstand / ARadius);
end;

function FaecherName(const APerson: TFaecherPerson): AnsiString;
begin
  Result := Trim(APerson.Name);
  if Trim(APerson.Vornamen) <> '' then
  begin
    if Result <> '' then Result := Result + ', ';
    Result := Result + Trim(APerson.Vornamen);
  end;
end;

function FaecherJahre(const APerson: TFaecherPerson;
  AInnersterOderMittlererRing: Boolean): AnsiString;
begin
  Result := '';
  if not AInnersterOderMittlererRing then Exit;
  if (Trim(APerson.Geburtsjahr) <> '') or (Trim(APerson.Sterbejahr) <> '') then
    Result := Trim(APerson.Geburtsjahr) + '-' + Trim(APerson.Sterbejahr);
end;

end.
