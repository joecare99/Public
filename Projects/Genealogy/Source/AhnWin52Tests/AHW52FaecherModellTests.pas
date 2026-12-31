unit AHW52FaecherModellTests;

{$mode objfpc}{$H+}

interface

uses fpcunit, testregistry;

type
  TFaecherModellTests = class(TTestCase)
  published
    procedure PersonenUndFormatierung;
    procedure UngueltigeEingaben;
    procedure Geometrie;
    procedure TextWinkelUndUTF8Cluster;
  end;

implementation

uses SysUtils, AHNFaecherQuelle, AHNFaecherModell;

type
  TTestFaecherQuelle = class(TFaecherQuelle)
  public
    procedure Oeffne; override;
    function LesePerson(ANummer: Integer;
      out APerson: TFaecherPerson): Boolean; override;
  end;

procedure TTestFaecherQuelle.Oeffne;
begin
end;

function TTestFaecherQuelle.LesePerson(ANummer: Integer;
  out APerson: TFaecherPerson): Boolean;
begin
  Result := ANummer in [10, 20, 30, 40];
  if not Result then Exit;
  APerson.Nummer := ANummer;
  APerson.Vater := 0;
  APerson.Mutter := 0;
  APerson.Name := 'Name' + IntToStr(ANummer);
  APerson.Vornamen := 'Anna';
  APerson.Geburtsjahr := '1920';
  APerson.Sterbejahr := '1995';
  case ANummer of
    10: begin APerson.Vater := 20; APerson.Mutter := 30; end;
    20: begin APerson.Vater := 40; APerson.Mutter := 99; end;
    30: APerson.Vater := 40;
  end;
end;

procedure TFaecherModellTests.PersonenUndFormatierung;
var
  Quelle: TTestFaecherQuelle;
  Personen: TFaecherPersonen;
begin
  Quelle := TTestFaecherQuelle.Create;
  try
    Personen := ErmittleFaecher(Quelle, 10, 4);
    AssertEquals(16, Length(Personen));
    AssertEquals(10, Personen[1].Nummer);
    AssertEquals(20, Personen[2].Nummer);
    AssertEquals(30, Personen[3].Nummer);
    AssertEquals(40, Personen[4].Nummer);
    AssertEquals(0, Personen[5].Nummer);
    AssertEquals(40, Personen[6].Nummer);
    AssertEquals(0, Personen[7].Nummer);
    AssertEquals(0, Personen[10].Nummer);
    AssertEquals('Name20, Anna', string(FaecherName(Personen[2])));
    AssertEquals('1920-1995', string(FaecherJahre(Personen[2], True)));
    AssertEquals('', string(FaecherJahre(Personen[2], False)));
    Personen[2].Sterbejahr := '';
    AssertEquals('1920-', string(FaecherJahre(Personen[2], True)));
    Personen[2].Geburtsjahr := '';
    AssertEquals('', string(FaecherJahre(Personen[2], True)));
  finally
    Quelle.Free;
  end;
end;

procedure TFaecherModellTests.UngueltigeEingaben;
var
  Quelle: TTestFaecherQuelle;
  Gefunden: Boolean;
begin
  Quelle := TTestFaecherQuelle.Create;
  try
    Gefunden := False;
    try
      ErmittleFaecher(Quelle, 10, FaecherMaxGenerationen + 1);
    except
      on E: Exception do
        Gefunden := Pos('Ungueltige Faecherdiagramm-Parameter', E.Message) > 0;
    end;
    AssertTrue('Zu viele Generationen muessen abgewiesen werden', Gefunden);
    Gefunden := False;
    try
      ErmittleFaecher(Quelle, 99, 2);
    except
      on E: Exception do
        Gefunden := Pos('Proband wurde nicht gefunden', E.Message) > 0;
    end;
    AssertTrue('Fehlender Proband muss abgewiesen werden', Gefunden);
  finally
    Quelle.Free;
  end;
end;

procedure TFaecherModellTests.Geometrie;
var
  G, Anzahl: Integer;
  Innen, Aussen, Flaeche, Erwartet: Double;
begin
  for Anzahl := 2 to FaecherMaxGenerationen do
  begin
    Erwartet := 0;
    for G := 1 to Anzahl - 1 do
    begin
      Innen := FaecherRadius(G - 1, Anzahl, 100, 1000);
      Aussen := FaecherRadius(G, Anzahl, 100, 1000);
      Flaeche := (Sqr(Aussen) - Sqr(Innen)) / (1 shl G);
      if G = 1 then Erwartet := Flaeche;
      AssertTrue('Alle Ahnenfelder haben gleiche Flaeche',
        Abs(Flaeche - Erwartet) < 0.000001);
      AssertTrue(Abs(FaecherWinkel(G, 0) + 112) < 0.000001);
      AssertTrue(Abs(FaecherWinkel(G, 1 shl G) - 112) < 0.000001);
      AssertTrue(Abs(FaecherWinkel(G, 1 shl (G - 1))) < 0.000001);
    end;
    AssertTrue(Abs(FaecherRadius(Anzahl - 1, Anzahl, 100, 1000) - 1000) < 0.000001);
  end;
  AssertTrue(Abs(FaecherBogenZeichenwinkel(-56, -100 * Pi / 12, 100) + 71) < 0.000001);
  AssertTrue(Abs(FaecherBogenZeichenwinkel(-56, 100 * Pi / 12, 100) + 41) < 0.000001);
  AssertTrue(Abs(FaecherBogenZeichenwinkel(28, 0, 100) - 28) < 0.000001);
end;

procedure TFaecherModellTests.TextWinkelUndUTF8Cluster;
var
  Cluster: TFaecherCluster;
  Text: AnsiString;
begin
  AssertTrue('84 bleibt 84',
    Abs(FaecherTextWinkel(84, 300, 100, 300, 500) - 84.0) < 0.000001);
  AssertTrue('0 bleibt 0',
    Abs(FaecherTextWinkel(0, 300, 100, 300, 500)) < 0.000001);
  AssertTrue('195 wird kanonisch -165 und zeigt nach unten',
    Abs(FaecherTextWinkel(195, 300, 100, 300, 500) - 15.0) < 0.000001);
  AssertTrue('-195 wird kanonisch 165 und zeigt nach unten',
    Abs(FaecherTextWinkel(-195, 300, 100, 300, 500) + 15.0) < 0.000001);
  AssertTrue('Radialtext links unten wird zur unteren Seitenmitte gedreht',
    Abs(FaecherTextWinkel(188, 100, 300, 300, 500) - 8.0) < 0.000001);
  AssertTrue('Radialtext rechts unten bleibt zur unteren Seitenmitte gedreht',
    Abs(FaecherTextWinkel(-8, 500, 300, 300, 500) + 8.0) < 0.000001);
  AssertTrue('Radialtext oben bleibt bei gleichem Abstand senkrecht',
    Abs(FaecherTextWinkel(90, 300, 100, 300, 500) - 90.0) < 0.000001);
  AssertTrue('Radialtext links oben liest nach innen statt auf dem Kopf',
    Abs(FaecherTextWinkel(97, 1113.3, 494.0, 1200, 1700) + 83.0) < 0.000001);
  AssertTrue('Radialtext rechts oben bleibt nach aussen lesbar',
    Abs(FaecherTextWinkel(83, 1286.7, 494.0, 1200, 1700) - 83.0) < 0.000001);
  AssertTrue('Tangentialtext links unten wird nicht auf -82 gefaltet',
    Abs(FaecherTextWinkel(98, 713.66, 1268.35, 1200, 1700) - 98.0) < 0.000001);
  AssertTrue('Tangentialtext rechts unten wird nicht auf 82 gefaltet',
    Abs(FaecherTextWinkel(-98, 1686.34, 1268.35, 1200, 1700) + 98.0) < 0.000001);

  Text := 'M'#195#188'ller';
  Cluster := FaecherTextCluster(Text);
  AssertEquals(6, Length(Cluster));
  AssertEquals(252, Integer(Cluster[1][1]));
  AssertEquals(#195#188, string(FaecherClusterText(Cluster[1])));
  AssertEquals('M'#195#188'ller', string(FaecherAnzeigeText(Text)));

  Text := 'M'#252'ller';
  Cluster := FaecherTextCluster(Text);
  AssertEquals(6, Length(Cluster));
  AssertEquals(252, Integer(Cluster[1][1]));
  AssertEquals('M'#195#188'ller', string(FaecherAnzeigeText(Text)));

  Text := 'e'#204#129'x';
  Cluster := FaecherTextCluster(Text);
  AssertEquals(2, Length(Cluster));
  AssertEquals(2, Length(Cluster[0]));

  Text := 'A'#240#159#152#128'B';
  Cluster := FaecherTextCluster(Text);
  AssertEquals(3, Length(Cluster));
  AssertEquals(2, Length(Cluster[1]));
  AssertEquals('A'#240#159#152#128'B', string(FaecherAnzeigeText(Text)));
end;

initialization
  RegisterTest(TFaecherModellTests);

end.
