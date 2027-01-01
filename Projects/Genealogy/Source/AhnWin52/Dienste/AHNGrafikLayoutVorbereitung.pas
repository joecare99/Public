unit AHNGrafikLayoutVorbereitung;

interface

uses Graphics, AHNVerwandtschaftsLayout, AHNGrafikTextQuelle,
  AHNGrafikTextVorbereitung;

type
  TGrafikLayoutOptionen = record
    Text: TGrafikTextVorbereitungsOptionen;
    Vertikal, MitBild, Zentriert: Boolean;
    Generationen, Anzahl, Zeilenhoehe, LueckenHalbspalten: Integer;
  end;

procedure BereiteNachfahrenLayoutVor(var ARaster: TChartRows; var ATexte: TChartTexts; var APersonen: TChartPersons;
  var AQuellX, AQuellY: array of Integer; AQuelle: TGrafikTextQuelle;
  ACanvas: TCanvas; const AOptionen: TGrafikLayoutOptionen;
  var ASlots: array of AnsiString; var AAnzahl, AMaxAnzahl: Integer;
  out AEinzug, AMaxX, AMaxY: Integer);
procedure BereiteVorfahrenLayoutVor(var ARaster: TChartRows; var ATexte: TChartTexts;
  const AKoordinaten: array of Integer; AQuelle: TGrafikTextQuelle;
  ACanvas: TCanvas; const AOptionen: TGrafikLayoutOptionen;
  var ASlots: array of AnsiString; var AAnzahl, AMaxAnzahl: Integer;
  out AEinzug, AMaximum: Integer);

implementation

uses AHNVerwandtschaftsRaster, AHNGrafikVorbereitungModell;

procedure BereiteNachfahrenLayoutVor(var ARaster: TChartRows; var ATexte: TChartTexts; var APersonen: TChartPersons;
  var AQuellX, AQuellY: array of Integer; AQuelle: TGrafikTextQuelle;
  ACanvas: TCanvas; const AOptionen: TGrafikLayoutOptionen;
  var ASlots: array of AnsiString; var AAnzahl, AMaxAnzahl: Integer;
  out AEinzug, AMaxX, AMaxY: Integer);
var
  Liste: AnsiString;
begin
  BereiteNachfahrenTexteVor(ARaster, ATexte, AQuellX, AQuellY, AOptionen.Vertikal,
    AQuelle, ACanvas, AOptionen.Text, ASlots, AAnzahl, AMaxAnzahl, Liste);
  AEinzug := BerechneGrafikBildhoehe(AMaxAnzahl, AOptionen.Zeilenhoehe, AOptionen.MitBild);
  if AOptionen.Vertikal then
    OrdneHistorischeNachfahrenVertikal(ARaster, APersonen, AQuellX, AQuellY,
      AOptionen.Generationen, AOptionen.Anzahl, Liste, AMaxX, AMaxY,
      AOptionen.Zentriert, AOptionen.LueckenHalbspalten)
  else
    OrdneHistorischeNachfahrenHorizontal(ARaster, APersonen, AOptionen.Generationen,
      AOptionen.Anzahl, AMaxX, AMaxY, AOptionen.Zentriert,
      AOptionen.LueckenHalbspalten);
end;

procedure BereiteVorfahrenLayoutVor(var ARaster: TChartRows; var ATexte: TChartTexts;
  const AKoordinaten: array of Integer; AQuelle: TGrafikTextQuelle;
  ACanvas: TCanvas; const AOptionen: TGrafikLayoutOptionen;
  var ASlots: array of AnsiString; var AAnzahl, AMaxAnzahl: Integer;
  out AEinzug, AMaximum: Integer);
begin
  BereiteVorfahrenTexteVor(ARaster, ATexte, AQuelle, ACanvas, AOptionen.Text,
    ASlots, AAnzahl, AMaxAnzahl);
  AEinzug := BerechneGrafikBildhoehe(AMaxAnzahl, AOptionen.Zeilenhoehe, AOptionen.MitBild);
  UebertrageVorfahrenKoordinaten(ARaster, AKoordinaten);
  if AOptionen.Vertikal then
  begin
    if AOptionen.Zentriert then
      OrdneVorfahrenZentriert(ARaster)
    else if AOptionen.LueckenHalbspalten > 0 then
      OrdneVorfahrenLueckenfuellung(ARaster, AOptionen.LueckenHalbspalten)
    else
      NormalisiereHorizontaleVorfahren(ARaster);
    AMaximum := VorfahrenRasterMaximum(ARaster, 0);
  end
  else
  begin
    OrdneHorizontaleVorfahren(ARaster);
    AMaximum := VorfahrenRasterMaximum(ARaster, 1);
  end;
end;

end.
