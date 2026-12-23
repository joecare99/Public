unit AHNGrafikVorbereitungModell;

interface

type
  TGrafikVorbereitungOptionen = record
    Skala: Extended;
    Zusatzbreite: Integer;
    Vorfahren, Vertikal, Vorschau, MitBild: Boolean;
  end;
  TGrafikVorbereitungMasse = record
    SchrittX, SchrittY, AbstandX, AbstandY, Kastenbreite: Integer;
    Schriftgroesse: Integer;
    Faktor: Extended;
  end;
  TNachfahrenStartMasse = record
    SchrittX, SchrittY, AbstandX, AbstandY, Kastenbreite: Integer;
  end;
  TGrafikInitialwerte = record
    Skala: Extended;
    Schriftgroesse, Kastenbreite, Zusatzbreite: Integer;
  end;

function BerechneGrafikVorbereitung(
  const AOptionen: TGrafikVorbereitungOptionen): TGrafikVorbereitungMasse;
function BerechneGrafikInitialwerte: TGrafikInitialwerte;
function BerechneGrafikStartbreite(ABreite: Integer; AMitBild: Boolean): Integer;
function BerechneNachfahrenStartMasse(ASkala: Extended; ABreite: Integer;
  AMitBild: Boolean): TNachfahrenStartMasse;
function BerechneGrafikBildhoehe(AZeilen, AZeilenhoehe: Integer;
  AMitBild: Boolean): Integer;

implementation

function BerechneGrafikInitialwerte: TGrafikInitialwerte;
begin
  Result.Skala := 0.63;
  Result.Schriftgroesse := Round(Result.Skala * 6);
  Result.Kastenbreite := Round(Result.Skala * 120);
  Result.Zusatzbreite := 20;
end;

function BerechneGrafikStartbreite(ABreite: Integer; AMitBild: Boolean): Integer;
begin
  Result := ABreite;
  if AMitBild then Inc(Result, 10);
end;

function BerechneNachfahrenStartMasse(ASkala: Extended; ABreite: Integer;
  AMitBild: Boolean): TNachfahrenStartMasse;
begin
  Result.SchrittX := Round(ASkala * 45);
  Result.SchrittY := Round(ASkala * 20);
  Result.AbstandX := Round(ASkala * 20);
  Result.AbstandY := Round(ASkala * 30);
  Result.Kastenbreite := BerechneGrafikStartbreite(ABreite, AMitBild);
end;

function BerechneGrafikVorbereitung(
  const AOptionen: TGrafikVorbereitungOptionen): TGrafikVorbereitungMasse;
var
  Faktor: Extended;
begin
  Faktor := 1;
  if not AOptionen.Vorschau then Faktor := 1.13;
  if AOptionen.Vorfahren then
  begin
    Result.SchrittX := Round(AOptionen.Skala * 45 * Faktor);
    Result.SchrittY := 20;
    if AOptionen.Vertikal then
    begin
      Result.AbstandX := Round(AOptionen.Skala * 20 * Faktor);
      Result.AbstandY := Round(AOptionen.Skala * 30 * Faktor);
    end
    else
    begin
      Result.AbstandX := Round(AOptionen.Skala * 30 * Faktor);
      Result.AbstandY := Round(AOptionen.Skala * 20 * Faktor);
    end;
    Result.Kastenbreite := Round(AOptionen.Skala * 120 * Faktor) + AOptionen.Zusatzbreite;
    if AOptionen.MitBild then Inc(Result.Kastenbreite, 10);
    Result.Schriftgroesse := Round(AOptionen.Skala * 9 * Faktor);
  end
  else
  begin
    if AOptionen.Vertikal then
    begin
      Result.SchrittX := Round(AOptionen.Skala * 45);
      Result.SchrittY := 30;
      Result.AbstandX := Round(AOptionen.Skala * 30);
      Result.AbstandY := Round(AOptionen.Skala * 75);
    end
    else
    begin
      Result.SchrittX := 30;
      Result.SchrittY := Round(AOptionen.Skala * 45);
      Result.AbstandX := Round(AOptionen.Skala * 90);
      Result.AbstandY := Round(AOptionen.Skala * 20);
    end;
    Result.Kastenbreite := Round(AOptionen.Skala * 120) + AOptionen.Zusatzbreite;
    Result.Schriftgroesse := Round(AOptionen.Skala * 9);
  end;
  Result.Faktor := Faktor;
end;

function BerechneGrafikBildhoehe(AZeilen, AZeilenhoehe: Integer;
  AMitBild: Boolean): Integer;
begin
  Result := 0;
  if AMitBild then Result := Round((AZeilen * AZeilenhoehe + AZeilenhoehe) * 4 / 5);
end;

end.
