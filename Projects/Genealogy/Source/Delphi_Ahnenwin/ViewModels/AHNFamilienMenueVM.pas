unit AHNFamilienMenueVM;

interface

uses AHNWinModel, AHNFamilienVerknuepfungVertrag;

type
  TFamilienMenueAnzeige = record
    Zustand: TFamilienMenueZustand;
    VaterNeu, VaterWaehlen, VaterEntfernen: string;
    MutterNeu, MutterWaehlen, MutterEntfernen: string;
  end;

  TFamilienMenueAktionAnzeige = record
    Bezug, Ziel: Integer;
    Art: TFamilienMenueArt;
    Trennen: Boolean;
    Caption: string;
  end;

  TFamilienMenueViewModel = class
  public
    class function BereiteVor(const AEingabe: TFamilienMenueEingabe):
      TFamilienMenueAnzeige; static;
    class function BereiteAktionVor(
      const AAktion: TFamilienMenueAktion): TFamilienMenueAktionAnzeige; static;
  end;

implementation

uses SysUtils;

class function TFamilienMenueViewModel.BereiteVor(
  const AEingabe: TFamilienMenueEingabe): TFamilienMenueAnzeige;
begin
  Result.Zustand := TFamilienMenueModel.Berechne(AEingabe);
  if AEingabe.NeutraleEltern then
  begin
    Result.VaterNeu := 'Neue Bezugsperson 2';
    Result.VaterWaehlen := 'Bezugsperson 2 w' + #228 + 'hlen';
    Result.VaterEntfernen := 'Bezugsperson 2 entfernen';
    Result.MutterNeu := 'Neue Bezugsperson 1';
    Result.MutterWaehlen := 'Bezugsperson 1 w' + #228 + 'hlen';
    Result.MutterEntfernen := 'Bezugsperson 1 entfernen';
  end
  else
  begin
    Result.VaterNeu := 'Neuer Vater';
    Result.VaterWaehlen := 'Vater w' + #228 + 'hlen';
    Result.VaterEntfernen := 'Vater entfernen';
    Result.MutterNeu := 'Neue Mutter';
    Result.MutterWaehlen := 'Mutter w' + #228 + 'hlen';
    Result.MutterEntfernen := 'Mutter entfernen';
  end;
end;

class function TFamilienMenueViewModel.BereiteAktionVor(
  const AAktion: TFamilienMenueAktion): TFamilienMenueAktionAnzeige;
begin
  Result.Bezug := AAktion.Bezug;
  Result.Ziel := AAktion.Ziel;
  Result.Art := AAktion.Art;
  Result.Trennen := AAktion.Trennen;
  Result.Caption := AAktion.Praefix + ': ' +
    StringReplace(Trim(AAktion.Name), '&', '&&', [rfReplaceAll]) +
    ' (' + IntToStr(AAktion.Ziel) + ')';
end;

end.
