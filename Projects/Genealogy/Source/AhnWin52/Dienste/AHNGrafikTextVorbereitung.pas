unit AHNGrafikTextVorbereitung;

interface

uses Graphics, AHNVerwandtschaftsLayout, AHNGrafikTextQuelle;

type
  TGrafikTextVorbereitungsOptionen = record
    Modus, Schrift: AnsiString;
    Religion, Beruf, Hausname: Boolean;
    Breite, Folgezeilen: Integer;
    Skala: Extended;
  end;

procedure BereiteVorfahrenTexteVor(var ARaster: TChartRows; var ATexte: TChartTexts;
  AQuelle: TGrafikTextQuelle; ACanvas: TCanvas;
  const AOptionen: TGrafikTextVorbereitungsOptionen;
  var ASlots: array of AnsiString; out AAnzahl: Integer;
  var AMaxAnzahl: Integer);
procedure BereiteNachfahrenTexteVor(var ARaster: TChartRows; var ATexte: TChartTexts;
  const AQuellX, AQuellY: array of Integer; AVertikal: Boolean;
  AQuelle: TGrafikTextQuelle; ACanvas: TCanvas;
  const AOptionen: TGrafikTextVorbereitungsOptionen;
  var ASlots: array of AnsiString; out AAnzahl: Integer;
  var AMaxAnzahl: Integer; out AVerarbeiteteListe: AnsiString);

implementation

uses Classes, SysUtils, StrUtils, AHNGrafikTextumbruchDienst,
  AHNVerwandtschaftsFormat;

procedure BereiteNachfahrenTexteVor(var ARaster: TChartRows; var ATexte: TChartTexts;
  const AQuellX, AQuellY: array of Integer; AVertikal: Boolean;
  AQuelle: TGrafikTextQuelle; ACanvas: TCanvas;
  const AOptionen: TGrafikTextVorbereitungsOptionen;
  var ASlots: array of AnsiString; out AAnzahl: Integer;
  var AMaxAnzahl: Integer; out AVerarbeiteteListe: AnsiString);
var
  Zeilen: TStringList;
  Zeile, I, Generation, Position: Integer;
  MarkierteListe, Nummer, GenerationText, PositionText, Meldung: AnsiString;
begin
  if Length(ASlots) < 20 then
    raise EArgumentException.Create('Zwanzig Grafiktextslots sind erforderlich.');
  SetLength(ATexte, Length(ARaster));
  AQuelle.Standardindex;
  Nummer := '';
  MarkierteListe := '';
  AVerarbeiteteListe := '';
  Generation := 1;
  Position := 1;
  Zeilen := TStringList.Create;
  try
    Zeile := 1;
    while ARaster[Zeile][2] > 0 do
    begin
      if AVertikal then
      begin
        ARaster[Zeile][0] := AQuellX[Zeile];
        ARaster[Zeile][1] := AQuellY[Zeile];
        if ARaster[Zeile][5] <> Generation then
        begin
          Generation := ARaster[Zeile][5];
          Position := 1;
        end;
      end;
      for I := 0 to 19 do
      begin
        ASlots[I] := '';
        ATexte[Zeile][I] := '';
      end;
      AQuelle.Positioniere(ARaster[Zeile][3]);
      AQuelle.ErstelleTexte(ARaster[Zeile][11], AOptionen.Modus,
        AOptionen.Religion, AOptionen.Beruf, AOptionen.Hausname, Zeilen);
      if AVertikal then
      begin
        FormatiereGrafikNummer(ARaster[Zeile][3], Nummer);
        if Pos(Nummer + '*', MarkierteListe) = 0 then
          MarkierteListe := MarkierteListe + Nummer + '*' +
            RightStr('0' + IntToStr(Generation), 2) + '*' +
            RightStr('00' + IntToStr(Position), 3) + '*'
        else
        begin
          GenerationText := Copy(MarkierteListe, Pos(Nummer, MarkierteListe) + 7, 2);
          PositionText := Copy(MarkierteListe, Pos(Nummer, MarkierteListe) + 10, 3);
          Meldung := '***' + #13#10 + 's.a. Gen. ' +
            IntToStr(StrToInt(GenerationText)) + ' Pos. ' +
            IntToStr(StrToInt(PositionText));
          Zeilen.Text := Zeilen.Text + Meldung + #13#10;
          AVerarbeiteteListe := AVerarbeiteteListe + Nummer + '*';
        end;
      end;
      Zeilen.Text := Zeilen.Text;
      BereiteGrafiktextVor(Zeilen, ACanvas, AOptionen.Schrift, AOptionen.Breite,
        AOptionen.Skala, ASlots, AAnzahl, AMaxAnzahl);
      for I := 0 to 19 do ATexte[Zeile][I] := ASlots[I];
      Inc(Zeile);
      if AVertikal then Inc(Position);
    end;
  finally
    Zeilen.Free;
  end;
end;

procedure BereiteVorfahrenTexteVor(var ARaster: TChartRows; var ATexte: TChartTexts;
  AQuelle: TGrafikTextQuelle; ACanvas: TCanvas;
  const AOptionen: TGrafikTextVorbereitungsOptionen;
  var ASlots: array of AnsiString; out AAnzahl: Integer;
  var AMaxAnzahl: Integer);
var
  Zeilen: TStringList;
  Zeile, I: Integer;
  Text: AnsiString;
begin
  if Length(ASlots) < 20 then
    raise EArgumentException.Create('Zwanzig Grafiktextslots sind erforderlich.');
  if (AOptionen.Folgezeilen < 0) or (AOptionen.Folgezeilen > 19) then
    raise EArgumentOutOfRangeException.Create('Folgezeilen');
  SetLength(ATexte, Length(ARaster));
  Zeilen := TStringList.Create;
  try
    Zeile := 1;
    while ARaster[Zeile][2] > 0 do
    begin
      for I := 0 to 19 do
      begin
        ASlots[I] := '';
        ATexte[Zeile][I] := '';
      end;
      AQuelle.Positioniere(ARaster[Zeile][3]);
      AQuelle.ErstelleTexte(ARaster[Zeile - 1][3], AOptionen.Modus,
        AOptionen.Religion, AOptionen.Beruf, AOptionen.Hausname, Zeilen);
      Zeilen.Text := Zeilen.Text;
      BereiteGrafiktextVor(Zeilen, ACanvas, AOptionen.Schrift, AOptionen.Breite,
        AOptionen.Skala, ASlots, AAnzahl, AMaxAnzahl);
      ATexte[Zeile][0] := ASlots[0];
      for I := 1 to AOptionen.Folgezeilen do
      begin
        Text := GrafikTrim(ASlots[I]);
        if Length(Text) > 0 then ATexte[Zeile][I] := Text;
      end;
      Inc(Zeile);
    end;
  finally
    Zeilen.Free;
  end;
end;

end.
