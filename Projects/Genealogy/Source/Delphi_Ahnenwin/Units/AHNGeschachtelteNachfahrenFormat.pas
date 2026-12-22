unit AHNGeschachtelteNachfahrenFormat;

interface

uses AHNGeschachtelteNachfahrenVertrag;

procedure FormatiereGeschachtelteStartperson(
  const APerson: TGeschachtelteStartperson; out AZeile, ATitel,
  AUntertitel: string);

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

end.
