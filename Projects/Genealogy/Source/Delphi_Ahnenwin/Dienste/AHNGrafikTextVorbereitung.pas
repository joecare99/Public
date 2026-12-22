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

procedure BereiteVorfahrenTexteVor(var ARaster: TChartRows;
  AQuelle: TGrafikTextQuelle; ACanvas: TCanvas;
  const AOptionen: TGrafikTextVorbereitungsOptionen;
  var ASlots: array of AnsiString; out AAnzahl: Integer;
  var AMaxAnzahl: Integer);

implementation

uses Classes, SysUtils, AHNGrafikTextumbruchDienst;

function RasterText(var ARaster: TChartRows; AZeile, ASlot: Integer): PAnsiString;
begin
  Result := PAnsiString(PAnsiChar(@ARaster) + 408 * AZeile + 72 + 4 * ASlot);
end;

procedure BereiteVorfahrenTexteVor(var ARaster: TChartRows;
  AQuelle: TGrafikTextQuelle; ACanvas: TCanvas;
  const AOptionen: TGrafikTextVorbereitungsOptionen;
  var ASlots: array of AnsiString; out AAnzahl: Integer;
  var AMaxAnzahl: Integer);
var
  Zeilen: TStringList;
  Zeile, I: Integer;
  Text: AnsiString;
begin
  Zeilen := TStringList.Create;
  try
    Zeile := 1;
    while ARaster[Zeile][2] > 0 do
    begin
      for I := 0 to 19 do
      begin
        ASlots[I] := '';
        RasterText(ARaster, Zeile, I)^ := '';
      end;
      AQuelle.Positioniere(ARaster[Zeile][3]);
      AQuelle.ErstelleTexte(ARaster[Zeile - 1][3], AOptionen.Modus,
        AOptionen.Religion, AOptionen.Beruf, AOptionen.Hausname, Zeilen);
      Zeilen.Text := Zeilen.Text;
      BereiteGrafiktextVor(Zeilen, ACanvas, AOptionen.Schrift, AOptionen.Breite,
        AOptionen.Skala, ASlots, AAnzahl, AMaxAnzahl);
      RasterText(ARaster, Zeile, 0)^ := ASlots[0];
      for I := 1 to AOptionen.Folgezeilen do
      begin
        Text := Trim(ASlots[I]);
        if Length(Text) > 0 then RasterText(ARaster, Zeile, I)^ := Text;
      end;
      Inc(Zeile);
    end;
  finally
    Zeilen.Free;
  end;
end;

end.
