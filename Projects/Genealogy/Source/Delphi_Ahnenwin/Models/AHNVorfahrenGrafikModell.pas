unit AHNVorfahrenGrafikModell;

interface

uses AHNVerwandtschaftsLayout, AHNVorfahrenGrafikQuelle;

type
  TVorfahrenGrafikOptionen = record
    Proband, Generationen: Integer;
    Verschiebung: Extended;
    Modus: AnsiString;
    MitBild: Boolean;
  end;

  TVorfahrenGrafikErgebnis = record
    Generation, Anzahl, Verschiedene: Integer;
    LetzteGenerationHatEltern: Boolean;
  end;

procedure ErmittleVorfahrenGrafik(var ARasterA, ARasterB: TChartRows;
  var AQuellKoordinaten: array of Integer; AQuelle: TVorfahrenGrafikQuelle;
  const AOptionen: TVorfahrenGrafikOptionen; out AErgebnis: TVorfahrenGrafikErgebnis);

implementation

uses SysUtils, Math, AHNVerwandtschaftsFormat, AHNGrafikPersonenQuelle;

procedure LeereZeile(var ARaster: TChartRows; AZeile: Integer);
begin
  ARaster[AZeile][0] := 0;
  ARaster[AZeile][1] := 0;
  ARaster[AZeile][2] := 0;
  ARaster[AZeile][3] := 0;
  ARaster[AZeile][5] := 0;
  ARaster[AZeile][7] := 0;
  ARaster[AZeile][8] := 0;
  ARaster[AZeile][10] := 0;
  PShortString(PAnsiChar(@ARaster) + 408 * AZeile + 152)^ := '';
  PShortString(PAnsiChar(@ARaster) + 408 * AZeile + 322)^ := '';
end;

procedure ErmittleVorfahrenGrafik(var ARasterA, ARasterB: TChartRows;
  var AQuellKoordinaten: array of Integer; AQuelle: TVorfahrenGrafikQuelle;
  const AOptionen: TVorfahrenGrafikOptionen; out AErgebnis: TVorfahrenGrafikErgebnis);
var
  I, Zeile, Spalte, Nummer, Vater, Mutter, Ebene: Integer;
  Kette, Gesehen, NummerText, VaterText, MutterText, Pfad, Geschlecht: AnsiString;
  Summe, VorherigeSumme, Wert: Extended;
  Person: TGrafikPersonStammdaten;
begin
  for I := 1 to High(ARasterA) do
  begin
    LeereZeile(ARasterA, I);
    LeereZeile(ARasterB, I);
  end;
  for I := 0 to 9999 do
  begin
    AQuellKoordinaten[102 * I] := 0;
    AQuellKoordinaten[102 * I + 1] := 0;
    AQuellKoordinaten[102 * I + 2] := 0;
  end;
  AQuelle.Oeffne;
  AErgebnis.Generation := 1;
  AErgebnis.Anzahl := 0;
  FormatiereGrafikNummer(AOptionen.Proband, Kette);
  Gesehen := '';
  Summe := 0;
  VorherigeSumme := 0;
  Zeile := 1;
  Spalte := 0;
  while (Zeile < 10000) and (Power(2.0, AOptionen.Generationen) > Zeile) do
  begin
    Nummer := StrToInt(Copy(Kette, 6 * (Zeile - 1) + 1, 6));
    if Nummer = 0 then
      Kette := Kette + '000000000000'
    else
    begin
      AQuelle.Positioniere(Nummer);
      Person := AQuelle.AktuellePerson;
      Nummer := Person.Nummer;
      FormatiereGrafikNummer(Nummer, NummerText);
      if Pos(NummerText + '*', Gesehen) = 0 then
        Gesehen := Gesehen + NummerText + '*';
      Inc(AErgebnis.Anzahl);
      Vater := Person.Vater;
      Mutter := Person.Mutter;
      FormatiereGrafikNummer(Vater, VaterText);
      FormatiereGrafikNummer(Mutter, MutterText);
      Kette := Kette + VaterText + MutterText;
      if Vater > 0 then ARasterA[Zeile][7] := Zeile * 2;
      if Mutter > 0 then ARasterA[Zeile][8] := Zeile * 2 + 1;
      ARasterA[Zeile][3] := Nummer;
      Inc(Spalte);
      if AOptionen.Modus = 'Vorgr1' then
      begin
        ARasterA[Zeile][1] := Spalte;
        ARasterA[Zeile][0] := AErgebnis.Generation + 2;
      end;
      if AOptionen.Modus = 'Vorgr2' then
      begin
        ARasterA[Zeile][0] := Spalte;
        ARasterA[Zeile][1] := AOptionen.Generationen - AErgebnis.Generation + 1;
      end;
      AQuellKoordinaten[102 * (Zeile - 1)] := ARasterA[Zeile][0];
      AQuellKoordinaten[102 * (Zeile - 1) + 1] := ARasterA[Zeile][1];
      Wert := Vater + Summe;
      Summe := Mutter + Wert;
    end;
    if AOptionen.MitBild then
    begin
      Pfad := AQuelle.Bildpfad(Nummer);
      if Pfad <> '' then
        PShortString(PAnsiChar(@ARasterA) + 408 * Zeile + 322)^ := Copy(Pfad, 1, 80);
    end;
    ARasterA[Zeile][5] := AErgebnis.Generation;
    ARasterA[Zeile][2] := Zeile;
    AQuellKoordinaten[102 * (Zeile - 1) + 2] := Zeile;
    Person := AQuelle.AktuellePerson;
    PShortString(PAnsiChar(@ARasterA) + 408 * Zeile + 152)^ := Copy(Person.ID, 1, 28);
    Wert := AOptionen.Verschiebung * Power(2.0, AErgebnis.Generation - 1);
    Nummer := Zeile mod Round(Power(2.0, AErgebnis.Generation - 1));
    PExtended(PAnsiChar(@ARasterA) + 408 * Zeile + 56)^ := Nummer + Wert;
    Geschlecht := UpperCase(Person.Geschlecht);
    if Geschlecht = 'M' then
      PWord(PAnsiChar(@ARasterA) + 408 * Zeile + 193)^ := $4D01;
    if Geschlecht = 'W' then
      PWord(PAnsiChar(@ARasterA) + 408 * Zeile + 193)^ := $5701;
    for Ebene := 1 to 20 do
      if Power(2.0, Ebene) - 1.0 = Zeile then
      begin
        VorherigeSumme := Summe;
        if Summe > 0 then
        begin
          Summe := 0;
          Spalte := 0;
          Inc(AErgebnis.Generation);
        end;
        Break;
      end;
    if VorherigeSumme = 0 then Break;
    Inc(Zeile);
  end;
  AErgebnis.Verschiedene := Round(Length(Gesehen) / 7);
  AErgebnis.LetzteGenerationHatEltern := VorherigeSumme > 0;
end;

end.
