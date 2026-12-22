unit AHNGeschachtelteNachfahrenFormat;

interface

uses AHNGeschachtelteNachfahrenDaten;

procedure FormatiereGeschachtelteStartperson(
  const APerson: TGeschachtelteStartperson; out AZeile, ATitel,
  AUntertitel: string);
function FormatiereGeschachteltePerson(const APerson: TGeschachteltePerson;
  const AEinrueckung, APartnerMarke, APartnerDatum: string;
  APartner: Boolean): string;
function GeschachtelteFormatRegeln: TGeschachtelteFormatRegeln;

implementation

uses SysUtils, AHNHelpers;

resourcestring
  NachfahrenTitel = 'Nachfahren von';

procedure FormatiereGeschachtelteStartperson(
  const APerson: TGeschachtelteStartperson; out AZeile, ATitel,
  AUntertitel: string);
var
  Untertitel, Datum, DatumKette: string;
begin
  Untertitel := UmlautObercase(APerson.Name) + ' ' + APerson.Vornamen + ', ' +
    APerson.Beruf + '  ' + APerson.Religion;
  DatumKette := '';
  if APerson.Gebjahr <> '' then
  begin
    Datum := DatumNormalisiertUnit1(APerson.Gebtag + '.' +
      APerson.Gebmonat + '.' + APerson.Gebjahr);
    DatumKette := ' * ' + Trim(Datum);
  end
  else if APerson.Taufjahr <> '' then
  begin
    Datum := DatumNormalisiertUnit1(APerson.Tauftag + '.' +
      APerson.Taufmonat + '.' + APerson.Taufjahr);
    DatumKette := ' ~ ' + Trim(Datum);
  end;
  if APerson.Stjahr <> '' then
  begin
    Datum := DatumNormalisiertUnit1(APerson.Sttag + '.' +
      APerson.Stmonat + '.' + APerson.Stjahr);
    DatumKette := DatumKette + ' + ' + Trim(Datum);
  end;
  AZeile := Untertitel + DatumKette;
  if APerson.Gebjahr <> '' then
    Untertitel := Untertitel + ' (' + APerson.Gebjahr + ' - '
  else
    Untertitel := Untertitel + ' ( - ';
  if APerson.Stjahr <> '' then
    Untertitel := Untertitel + APerson.Stjahr + ')'
  else
    Untertitel := Untertitel + ')';
  ATitel := NachfahrenTitel;
  AUntertitel := Untertitel;
end;

function FormatiereGeschachteltePerson(const APerson: TGeschachteltePerson;
  const AEinrueckung, APartnerMarke, APartnerDatum: string;
  APartner: Boolean): string;
var
  Datum, Name, Praefix: string;
begin
  Datum := '';
  if (APerson.Gebjahr <> '') or (APerson.Gebort <> '') then
    Datum := ' * ' + DatumNormalisiertUnit1(APerson.Gebtag + '.' +
      APerson.Gebmonat + '.' + APerson.Gebjahr)
  else if (APerson.Taufjahr <> '') or (APerson.Taufort <> '') then
    Datum := ' ~ ' + DatumNormalisiertUnit1(APerson.Tauftag + '.' +
      APerson.Taufmonat + '.' + APerson.Taufjahr);
  if (APerson.Stjahr <> '') or (APerson.Stort <> '') then
    Datum := Datum + DatumNormalisiertUnit1(APerson.Sttag + '.' +
      APerson.Stmonat + '.' + APerson.Stjahr)
  else if (APerson.Begjahr <> '') or (APerson.Begort <> '') then
    Datum := Datum + DatumNormalisiertUnit1(APerson.Begtag + '.' +
      APerson.Begmonat + '.' + APerson.Begjahr);
  Name := UmlautObercase(APerson.Name);
  Praefix := AEinrueckung;
  if APartner then
  begin
    Praefix := Praefix + APartnerMarke;
    if AEinrueckung <> '' then Praefix := Praefix + ' ';
    Praefix := Praefix + APartnerDatum + ' : ';
  end;
  Result := Praefix + Name + ' ' + APerson.Vornamen + ' ' + Datum;
end;

function ErgaenzePartnerkette(const AKette: string;
  const APartner: TGeschachteltePartnerDaten): string;
begin
  Result := AKette + Zahl6(APartner.Nummer);
  if (APartner.Sajahr <> '') or (APartner.Saort <> '') then
    Result := Result + Format('%2s', [APartner.Satag]) + '.' +
      Format('%2s', [APartner.Samonat]) + '.' + Format('%4s', [APartner.Sajahr])
  else
    Result := Result + Format('%2s', [APartner.Htag]) + '.' +
      Format('%2s', [APartner.Hmonat]) + '.' + Format('%4s', [APartner.Hjahr]);
  if Pos('Ehes', APartner.Verbindung) > 0 then Result := Result + 'E'
  else Result := Result + ' ';
end;

function AnzahlPartnerkette(const AKette: string): Integer;
begin
  Result := Round(Length(AKette) / 17);
end;

function NummerPartnerkette(const AKette: string; AIndex: Integer): Integer;
begin
  Result := StrToInt(Copy(AKette, (AIndex - 1) * 17 + 1, 6));
end;

function MarkePartnerkette(const AKette: string; AIndex: Integer): string;
begin
  if Copy(AKette, (AIndex - 1) * 17 + 17, 1) = 'E' then Result := 'oo'
  else Result := 'o-o';
end;

function DatumPartnerkette(const AKette: string; AIndex: Integer): string;
begin
  Result := Copy(AKette, (AIndex - 1) * 17 + 7, 10);
end;

function Einrueckung(AEbene: Integer): string;
begin
  case AEbene of
    1: Result := '- -     ';
    2: Result := '- - -       ';
  else
    Result := '- - - -         ';
  end;
end;

function PartnerEinrueckung(AEbene: Integer): string;
begin
  case AEbene of
    0: Result := '';
    1: Result := '        ';
  else
    Result := '             ';
  end;
end;

function GeschachtelteFormatRegeln: TGeschachtelteFormatRegeln;
begin
  Result.Ergaenzen := ErgaenzePartnerkette;
  Result.Anzahl := AnzahlPartnerkette;
  Result.Nummer := NummerPartnerkette;
  Result.Marke := MarkePartnerkette;
  Result.Datum := DatumPartnerkette;
  Result.Einrueckung := Einrueckung;
  Result.PartnerEinrueckung := PartnerEinrueckung;
end;

end.
