unit AHNSpitzbasisAuswahl;

interface

uses AHNSpitzbasisVertrag;

function IstSpitzenAhn(const AZugriff: TSpitzbasisAuswahlZugriff): Boolean;
function HatBasisAlter(const AZugriff: TSpitzbasisAuswahlZugriff): Boolean;
function SpitzbasisAuswahlRegeln: TSpitzbasisAuswahlRegeln;

implementation

uses SysUtils;

const
  UnbekannterName = 'NN';
  MindestBasisAlter = 50;

function IstSpitzenAhn(const AZugriff: TSpitzbasisAuswahlZugriff): Boolean;
begin
  Result := (AZugriff.LeseVater = 0) and (AZugriff.LeseMutter = 0) and
    (Trim(AZugriff.LeseWert(sbName)) <> '') and
    (AZugriff.LeseWert(sbName) <> UnbekannterName);
end;

function HatBasisAlter(const AZugriff: TSpitzbasisAuswahlZugriff): Boolean;
var
  GeburtsJahr, SterbeJahr: Integer;
begin
  Result := (AZugriff.LeseWert(sbName) <> '') and
    TryStrToInt(Trim(AZugriff.LeseWert(sbGebjahr)), GeburtsJahr) and
    TryStrToInt(Trim(AZugriff.LeseWert(sbStjahr)), SterbeJahr) and
    (SterbeJahr - GeburtsJahr >= MindestBasisAlter);
end;

function SpitzbasisAuswahlRegeln: TSpitzbasisAuswahlRegeln;
begin
  Result.SpitzenAhn := IstSpitzenAhn;
  Result.BasisAlter := HatBasisAlter;
end;

end.
