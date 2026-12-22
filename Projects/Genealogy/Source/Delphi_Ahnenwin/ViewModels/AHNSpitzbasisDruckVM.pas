unit AHNSpitzbasisDruckVM;

interface

uses AHNSpitzbasisVertrag, AHNSpitzbasisDruckDienst;

procedure SpitzbasisLebensdatenFormatieren(
  const AZugriff: TSpitzbasisLebensdatenZugriff);

type
  TSpitzbasisDruckViewModel = class
  private
    FDienst: TSpitzbasisDruckDienst;
  public
    constructor Create(ADienst: TSpitzbasisDruckDienst);
    function Druckbefehl(AArt: TSpitzbasisArt): TSpitzbasisDruckErgebnis;
  end;

implementation

uses SysUtils, AHNHelpers, AHNLebensdatenUIStrings;

procedure SpitzbasisLebensdatenFormatieren(
  const AZugriff: TSpitzbasisLebensdatenZugriff);
var
  Datum: string;
begin
  if (AZugriff.LeseWert(sbGebjahr) <> '') or
    (AZugriff.LeseWert(sbGebort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(AZugriff.LeseWert(sbGebtag) + '.' +
      AZugriff.LeseWert(sbGebmonat) + '.' + AZugriff.LeseWert(sbGebjahr));
    AZugriff.SchreibeText(AZugriff.LeseText + LebensdatenGeburt + Datum +
      ' ' + AZugriff.LeseWert(sbGebort));
  end
  else if (AZugriff.LeseWert(sbTaufjahr) <> '') or
    (AZugriff.LeseWert(sbTaufort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(AZugriff.LeseWert(sbTauftag) + '.' +
      AZugriff.LeseWert(sbTaufmonat) + '.' + AZugriff.LeseWert(sbTaufjahr));
    AZugriff.SchreibeText(AZugriff.LeseText + LebensdatenTaufe + Datum +
      ' ' + AZugriff.LeseWert(sbTaufort));
  end;
  if (AZugriff.LeseWert(sbStjahr) <> '') or
    (AZugriff.LeseWert(sbStort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(AZugriff.LeseWert(sbSttag) + '.' +
      AZugriff.LeseWert(sbStmonat) + '.' + AZugriff.LeseWert(sbStjahr));
    AZugriff.SchreibeText(AZugriff.LeseText + LebensdatenTod + Datum +
      ' ' + AZugriff.LeseWert(sbStort));
  end
  else if (AZugriff.LeseWert(sbBegjahr) <> '') or
    (AZugriff.LeseWert(sbBegort) <> '') then
  begin
    Datum := DatumNormalisiertUnit1(AZugriff.LeseWert(sbBegtag) + '.' +
      AZugriff.LeseWert(sbBegmonat) + '.' + AZugriff.LeseWert(sbBegjahr));
    AZugriff.SchreibeText(AZugriff.LeseText + LebensdatenBestattung + Datum +
      ' ' + AZugriff.LeseWert(sbBegort));
  end;
end;

constructor TSpitzbasisDruckViewModel.Create(
  ADienst: TSpitzbasisDruckDienst);
begin
  inherited Create;
  if ADienst = nil then
    raise Exception.Create('Der Ahnenlisten-Druckdienst fehlt.');
  FDienst := ADienst;
end;

function TSpitzbasisDruckViewModel.Druckbefehl(
  AArt: TSpitzbasisArt): TSpitzbasisDruckErgebnis;
begin
  Result := FDienst.Ausfuehren(AArt);
end;

end.
