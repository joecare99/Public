unit AHW52NachfahrenGrafikModellTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TNachfahrenGrafikModellTests = class(TTestCase)
  published
    procedure ErmittlungEntsprichtDelphiReferenz;
  end;

implementation

uses
  SysUtils, AHNVerwandtschaftsLayout, AHNVerwandtschaftsRaster, AHNGrafikPersonenQuelle,
  AHNNachfahrenGrafikQuelle, AHNNachfahrenGrafikModell;

type
  TTestBild = class(TInterfacedObject, IAHNGrafikBild)
    function Laden: TBytes;
  end;

  TTestQuelle = class(TNachfahrenGrafikQuelle)
  public
    Aktuell, Verbindung: Integer;
    function PruefeStart(ANummer, AJahresfilter: Integer): Boolean; override;
    procedure Standardindex; override;
    function Positioniere(ANummer: Integer): Boolean; override;
    function AktuellePerson: TGrafikPersonStammdaten; override;
    function StarteVerbindungen(ANummer: Integer): Boolean; override;
    function VerbindungAktiv(ANummer: Integer): Boolean; override;
    function Partnernummer: Integer; override;
    procedure NaechsteVerbindung; override;
    function KinderZuPartner(ANummer: Integer;
      const APartnerGeschlecht: AnsiString): TGrafikKinder; override;
    function DirekteKinder(ANummer: Integer): TGrafikKindListe; override;
    function Bild(ANummer: Integer): IAHNGrafikBild; override;
  end;

function TTestQuelle.PruefeStart(ANummer, AJahresfilter: Integer): Boolean;
begin
  if AJahresfilter = 0 then ;
  Result := ANummer = 1;
end;

procedure TTestQuelle.Standardindex;
begin
end;

function TTestQuelle.Positioniere(ANummer: Integer): Boolean;
begin
  Result := (ANummer >= 1) and (ANummer <= 7);
  if Result then Aktuell := ANummer;
end;

function TTestQuelle.AktuellePerson: TGrafikPersonStammdaten;
begin
  Result.Nummer := Aktuell;
  Result.Vater := 0;
  Result.Mutter := 0;
  if Aktuell >= 4 then Result.Vater := 1;
  if Aktuell = 4 then Result.Mutter := 2;
  if Aktuell = 6 then Result.Mutter := 3;
  Result.ID := 'P' + IntToStr(Aktuell) + StringOfChar(AnsiChar('L'), 80) + UTF8String('ä');
  if (Aktuell = 2) or (Aktuell = 3) then Result.Geschlecht := 'w'
  else Result.Geschlecht := 'm';
end;

function TTestQuelle.StarteVerbindungen(ANummer: Integer): Boolean;
begin
  Verbindung := 0;
  Result := ANummer = 1;
end;

function TTestQuelle.VerbindungAktiv(ANummer: Integer): Boolean;
begin
  Result := (ANummer = 1) and (Verbindung < 3);
end;

function TTestQuelle.Partnernummer: Integer;
begin
  case Verbindung of
    0: Result := 2;
    1: Result := 3;
  else
    Result := 99;
  end;
end;

procedure TTestQuelle.NaechsteVerbindung;
begin
  Inc(Verbindung);
end;

function TTestQuelle.KinderZuPartner(ANummer: Integer;
  const APartnerGeschlecht: AnsiString): TGrafikKinder;
begin
  if (ANummer = 0) and (APartnerGeschlecht = '') then ;
  Result := nil;
  SetLength(Result, 2);
  if Aktuell = 2 then
  begin
    Result[0].Nummer := 4;
    Result[0].AndererElternteil := 2;
    Result[1].Nummer := 5;
    Result[1].AndererElternteil := 0;
  end
  else
  begin
    Result[0].Nummer := 5;
    Result[0].AndererElternteil := 0;
    Result[1].Nummer := 6;
    Result[1].AndererElternteil := 3;
  end;
end;

function TTestQuelle.DirekteKinder(ANummer: Integer): TGrafikKindListe;
var
  I: Integer;
begin
  Result := nil;
  if ANummer = 1 then
  begin
    SetLength(Result, 4);
    for I := 0 to 3 do Result[I] := I + 4;
  end;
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
  if ANummer = 2 then Result := TTestBild.Create
  else Result := nil;
end;

procedure TNachfahrenGrafikModellTests.ErmittlungEntsprichtDelphiReferenz;
var
  RasterA, RasterB: ^TChartRows;
  Personen: TChartPersons;
  Quelle: TTestQuelle;
  Slots: array[0..19] of AnsiString;
  Optionen: TNachfahrenGrafikOptionen;
  Ergebnis: TNachfahrenGrafikErgebnis;
  Bilddaten: TBytes;
begin
  New(RasterA);
  New(RasterB);
  FillChar(RasterA^, SizeOf(RasterA^), 0);
  FillChar(RasterB^, SizeOf(RasterB^), 0);
  Quelle := TTestQuelle.Create;
  try
    InitialisiereNachfahrenRaster(RasterA^, RasterB^);
    Optionen.Proband := 1;
    Optionen.Generationen := 2;
    Optionen.Modus := 'Nachgr1';
    Optionen.MitBild := True;
    Personen := nil;
    Slots[0] := '';
    FillChar(Slots, SizeOf(Slots), 0);
    ErmittleNachfahrenGrafik(RasterA^, Personen, Slots, Quelle, Optionen, Ergebnis);
    AssertEquals(8, Ergebnis.NaechsteZeile);
    AssertEquals(5, Ergebnis.MaxSpalte);
    AssertEquals(3, Ergebnis.Generation);
    AssertEquals(1, RasterA^[1][3]);
    AssertEquals(2, RasterA^[2][3]);
    AssertEquals(3, RasterA^[3][3]);
    AssertEquals(4, RasterA^[4][3]);
    AssertEquals(7, RasterA^[7][3]);
    AssertEquals(1, RasterA^[2][10]);
    AssertEquals(1, RasterA^[2][11]);
    AssertEquals(2, RasterA^[3][12]);
    AssertEquals(1, RasterA^[4][7]);
    AssertEquals(2, RasterA^[4][8]);
    AssertEquals(3, RasterA^[6][8]);
    AssertTrue(Personen[2].Bild <> nil);
    Bilddaten := Personen[2].Bild.Laden;
    AssertEquals(2, Length(Bilddaten));
    AssertEquals(42, Integer(Bilddaten[0]));
    AssertEquals(255, Integer(Bilddaten[1]));
    AssertEquals('P2' + StringOfChar(AnsiChar('L'), 80) + UTF8String('ä'), string(Personen[2].ID));
    AssertEquals('W', string(Personen[2].Geschlecht));
    AssertEquals(2, RasterA^[4][0]);
    AssertEquals(1, RasterA^[4][1]);
    InitialisiereNachfahrenRaster(RasterA^, RasterB^);
    Optionen.Modus := 'Nachgr2';
    Optionen.MitBild := False;
    ErmittleNachfahrenGrafik(RasterA^, Personen, Slots, Quelle, Optionen, Ergebnis);
    AssertTrue(Personen[2].Bild = nil);
    AssertEquals(1, RasterA^[4][0]);
    AssertEquals(2, RasterA^[4][1]);
  finally
    Quelle.Free;
    Dispose(RasterB);
    Dispose(RasterA);
  end;
end;

initialization
  RegisterTest(TNachfahrenGrafikModellTests);

end.
