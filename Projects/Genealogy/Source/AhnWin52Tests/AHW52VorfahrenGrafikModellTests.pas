unit AHW52VorfahrenGrafikModellTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TVorfahrenGrafikModellTests = class(TTestCase)
  published
    procedure ErmittlungEntsprichtDelphiReferenz;
    procedure ErmittlungssitzungMeldetObVorfahrenVorhandenSind;
  end;

implementation

uses
  Classes, SysUtils, AHNVerwandtschaftsLayout, AHNGrafikPersonenQuelle,
  AHNVorfahrenGrafikQuelle, AHNVorfahrenGrafikModell,
  AHNGrafikLayoutSitzung, AHNGrafikErmittlungSitzung;

type
  TTestBild = class(TInterfacedObject, IAHNGrafikBild)
    function Laden: TBytes;
  end;

  TTestQuelle = class(TVorfahrenGrafikQuelle)
  public
    Aktuell: Integer;
    KeineVorfahren: Boolean;
    Aufrufe: TStringList;
    procedure Oeffne; override;
    procedure Positioniere(ANummer: Integer); override;
    function AktuellePerson: TGrafikPersonStammdaten; override;
    function Bild(ANummer: Integer): IAHNGrafikBild; override;
  end;

procedure TTestQuelle.Oeffne;
begin
  Aktuell := 1;
  Aufrufe.Add('Open');
end;

procedure TTestQuelle.Positioniere(ANummer: Integer);
begin
  Aufrufe.Add(IntToStr(ANummer));
  if (ANummer >= 1) and (ANummer <= 4) then Aktuell := ANummer;
end;

function TTestQuelle.AktuellePerson: TGrafikPersonStammdaten;
begin
  Result.Nummer := Aktuell;
  Result.Vater := 0;
  Result.Mutter := 0;
  if not KeineVorfahren then
    case Aktuell of
      1: begin Result.Vater := 2; Result.Mutter := 3; end;
      2, 3: Result.Vater := 4;
    end;
  Result.ID := 'P' + IntToStr(Aktuell) + StringOfChar(AnsiChar('L'), 80) + UTF8String('ä');
  if Aktuell = 3 then Result.Geschlecht := 'w'
  else Result.Geschlecht := 'm';
end;

function TTestBild.Laden: TBytes;
begin
  Result := nil;
  SetLength(Result, 2);
  Result[0] := 42;
  Result[1] := 255;
end;

function TTestQuelle.Bild(ANummer: Integer): IAHNGrafikBild;
begin
  if ANummer = 4 then Result := TTestBild.Create
  else Result := nil;
end;

procedure TVorfahrenGrafikModellTests.ErmittlungssitzungMeldetObVorfahrenVorhandenSind;
var
  RasterA, RasterB: ^TChartRows;
  Koordinaten: PGrafikVorfahrenKoordinaten;
  Zustand: TGrafikErmittlungZustand;
  Quelle: TTestQuelle;
begin
  New(RasterA);
  New(RasterB);
  New(Koordinaten);
  FillChar(RasterA^, SizeOf(RasterA^), 0);
  FillChar(RasterB^, SizeOf(RasterB^), 0);
  FillChar(Koordinaten^, SizeOf(Koordinaten^), 0);
  Quelle := TTestQuelle.Create;
  Quelle.Aufrufe := TStringList.Create;
  try
    Zustand := Default(TGrafikErmittlungZustand);
    Zustand.Layout.Zeichnen.RasterA := RasterA;
    Zustand.Layout.Zeichnen.RasterB := RasterB;
    Zustand.Layout.VorfahrenKoordinaten := Koordinaten;
    Zustand.Layout.Modus := 'Vorgr1';
    Zustand.Layout.Zeichnen.Proband := 1;
    Zustand.Layout.Zeichnen.Generationen := 4;
    Zustand.WunschGenerationen := 4;

    Quelle.KeineVorfahren := True;
    ErmittleVorfahrenInSitzung(Quelle, True, Zustand);
    AssertTrue(Zustand.Erfolgreich);
    AssertFalse(Zustand.Gefunden);

    Quelle.KeineVorfahren := False;
    Zustand.WunschGenerationen := 1;
    Zustand.Layout.Zeichnen.Generationen := 1;
    ErmittleVorfahrenInSitzung(Quelle, True, Zustand);
    AssertTrue(Zustand.Erfolgreich);
    AssertTrue(Zustand.Gefunden);

    Zustand.WunschGenerationen := 4;
    Zustand.Layout.Zeichnen.Generationen := 4;
    ErmittleVorfahrenInSitzung(Quelle, True, Zustand);
    AssertTrue(Zustand.Erfolgreich);
    AssertTrue(Zustand.Gefunden);
  finally
    Quelle.Aufrufe.Free;
    Quelle.Free;
    Dispose(Koordinaten);
    Dispose(RasterB);
    Dispose(RasterA);
  end;
end;

procedure TVorfahrenGrafikModellTests.ErmittlungEntsprichtDelphiReferenz;
var
  RasterA, RasterB: ^TChartRows;
  Personen: TChartPersons;
  Quelle: TTestQuelle;
  Koordinaten: array of Integer;
  Optionen: TVorfahrenGrafikOptionen;
  Ergebnis: TVorfahrenGrafikErgebnis;
  Bilddaten: TBytes;
begin
  New(RasterA);
  New(RasterB);
  FillChar(RasterA^, SizeOf(RasterA^), 0);
  FillChar(RasterB^, SizeOf(RasterB^), 0);
  Koordinaten := nil;
  SetLength(Koordinaten, 102 * 10000);
  Personen := nil;
  Quelle := TTestQuelle.Create;
  Quelle.Aufrufe := TStringList.Create;
  try
    Optionen.Proband := 1;
    Optionen.Generationen := 4;
    Optionen.Verschiebung := 1;
    Optionen.Modus := 'Vorgr1';
    Optionen.MitBild := True;
    ErmittleVorfahrenGrafik(RasterA^, RasterB^, Personen, Koordinaten, Quelle, Optionen, Ergebnis);
    AssertEquals('Open,1,2,3,4,4', StringReplace(
      Trim(Quelle.Aufrufe.Text), LineEnding, ',', [rfReplaceAll]));
    AssertEquals(3, Ergebnis.Generation);
    AssertEquals(5, Ergebnis.Anzahl);
    AssertEquals(4, Ergebnis.Verschiedene);
    AssertFalse(Ergebnis.LetzteGenerationHatEltern);
    AssertEquals(2, RasterA^[1][7]);
    AssertEquals(3, RasterA^[1][8]);
    AssertEquals(4, RasterA^[2][7]);
    AssertEquals(0, RasterA^[2][8]);
    AssertEquals(4, RasterA^[4][3]);
    AssertEquals(0, RasterA^[5][3]);
    AssertEquals(4, RasterA^[6][3]);
    AssertEquals(3, RasterA^[1][0]);
    AssertEquals(1, RasterA^[1][1]);
    AssertEquals('P3' + StringOfChar(AnsiChar('L'), 80) + UTF8String('ä'), string(Personen[3].ID));
    AssertEquals('W', string(Personen[3].Geschlecht));
    AssertTrue(Personen[4].Bild <> nil);
    Bilddaten := Personen[4].Bild.Laden;
    AssertEquals(2, Length(Bilddaten));
    AssertEquals(42, Integer(Bilddaten[0]));
    AssertEquals(255, Integer(Bilddaten[1]));
    AssertTrue(Personen[5].Bild = nil);
    AssertEquals(3, Koordinaten[0]);
    Optionen.Modus := 'Vorgr2';
    Optionen.Generationen := 2;
    Quelle.Aufrufe.Clear;
    ErmittleVorfahrenGrafik(RasterA^, RasterB^, Personen, Koordinaten, Quelle, Optionen, Ergebnis);
    AssertEquals(3, Ergebnis.Anzahl);
    AssertTrue(Ergebnis.LetzteGenerationHatEltern);
    AssertEquals(1, RasterA^[1][0]);
    AssertEquals(2, RasterA^[1][1]);
    AssertEquals(0, RasterA^[4][2]);
    AssertTrue(Personen[4].Bild = nil);
  finally
    Quelle.Aufrufe.Free;
    Quelle.Free;
    Dispose(RasterB);
    Dispose(RasterA);
  end;
end;

initialization
  RegisterTest(TVorfahrenGrafikModellTests);

end.
