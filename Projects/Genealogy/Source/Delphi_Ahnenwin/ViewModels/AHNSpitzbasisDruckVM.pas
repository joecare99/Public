unit AHNSpitzbasisDruckVM;

interface

uses AHNSpitzbasisVertrag, AHNSpitzbasisDruckDienst;

procedure SpitzbasisLebensdatenFormatieren(
  const AZugriff: TSpitzbasisLebensdatenZugriff);
function SpitzbasisHinweisFormatieren(AArt: TSpitzbasisHinweisArt;
  const AVerbindung: string): string;
procedure SpitzbasisKopfFormatieren(const AZugriff: TSpitzbasisKopfZugriff;
  AProbandenAhnen: Boolean; const AHinweis: string);
function SpitzbasisFormatierung: TSpitzbasisFormatierung;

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

function SpitzbasisHinweisFormatieren(AArt: TSpitzbasisHinweisArt;
  const AVerbindung: string): string;
begin
  if AArt = sbhNachfahren then
    Result := SpitzbasisNachfahren
  else if Pos('Ehes', AVerbindung) > 0 then
    Result := SpitzbasisEhe
  else
    Result := SpitzbasisAndereVerbindung;
end;

procedure SpitzbasisKopfFormatieren(const AZugriff: TSpitzbasisKopfZugriff;
  AProbandenAhnen: Boolean; const AHinweis: string);
var
  TextName: string;
begin
  AZugriff.SchreibeNummer(Format('%6s', [IntToStr(AZugriff.LeseNummer)]));
  if AProbandenAhnen then
    TextName := '[' + FloatToStr(AZugriff.LeseKek) + '] ' +
      AZugriff.LeseWert(sbName) + ' ' + AZugriff.LeseWert(sbVornamen) + ' ' + AHinweis
  else
    TextName := AZugriff.LeseWert(sbName) + ' ' +
      AZugriff.LeseWert(sbVornamen) + ' ' + AHinweis;
  AZugriff.SchreibeText(TextName);
end;

function SpitzbasisFormatierung: TSpitzbasisFormatierung;
begin
  Result.Hinweis := SpitzbasisHinweisFormatieren;
  Result.Kopf := SpitzbasisKopfFormatieren;
  Result.Lebensdaten := SpitzbasisLebensdatenFormatieren;
end;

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
