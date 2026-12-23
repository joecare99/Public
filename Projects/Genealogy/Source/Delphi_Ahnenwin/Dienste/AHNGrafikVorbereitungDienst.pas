unit AHNGrafikVorbereitungDienst;

interface

uses Graphics, AHNGrafikVorbereitungModell;

procedure BereiteGrafikCanvas(AAusgabe, AVorschau, ADrucker: TCanvas;
  const AOptionen: TGrafikVorbereitungOptionen;
  out AMasse: TGrafikVorbereitungMasse; out AZeilenhoehe: Integer);

implementation

procedure BereiteGrafikCanvas(AAusgabe, AVorschau, ADrucker: TCanvas;
  const AOptionen: TGrafikVorbereitungOptionen;
  out AMasse: TGrafikVorbereitungMasse; out AZeilenhoehe: Integer);
var
  Druckfaktor: Extended;
begin
  AMasse := BerechneGrafikVorbereitung(AOptionen);
  AAusgabe.Font.Name := 'Arial';
  AAusgabe.Font.Size := AMasse.Schriftgroesse;
  AZeilenhoehe := 2 - AAusgabe.Font.Height;
  if not AOptionen.Vorfahren then
  begin
    AVorschau.Font.Size := Round(AOptionen.Skala * 9);
    AZeilenhoehe := 2 - AVorschau.Font.Height;
  end;
  if ADrucker = AAusgabe then
  begin
    if AOptionen.Vorfahren then
    begin
      if AOptionen.Vertikal then Druckfaktor := 6.0 else Druckfaktor := 7.0;
    end
    else Druckfaktor := 0.6;
    ADrucker.Font.Name := 'Arial';
    ADrucker.Font.Size := Round(AOptionen.Skala * 9);
    ADrucker.Pen.Width := Round(AVorschau.Pen.Width * Druckfaktor);
    if AOptionen.Vorschau then AMasse.Faktor := Druckfaktor;
  end;
end;

end.
