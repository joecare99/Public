unit AHNGeschachtelteNachfahrenFormat;

interface

uses AHNGeschachtelteNachfahrenVertrag;

procedure FormatiereGeschachtelteStartperson(
  const APerson: TGeschachtelteStartperson; out AZeile, ATitel,
  AUntertitel: string);
function FormatiereGeschachteltePerson(const APerson: TGeschachteltePerson;
  const AEinrueckung, APartnerMarke, APartnerDatum: string;
  APartner: Boolean): string;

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

end.
