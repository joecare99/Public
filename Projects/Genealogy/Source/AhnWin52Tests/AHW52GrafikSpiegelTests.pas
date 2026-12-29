unit AHW52GrafikSpiegelTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TGrafikSpiegelTests = class(TTestCase)
  published
    procedure VorfahrenTexteUndWiederverwendung;
    procedure NachfahrenTexteUndWiederverwendung;
  end;

implementation

uses SysUtils, AHNGrafikPersonenQuelle, AHNNachfahrenGrafikQuelle,
  AHNVorfahrenSpiegelQuelle, AHNNachfahrenSpiegelQuelle,
  AHNGrafikSpiegelSitzung;

type
  TVorfahrenQuelle = class(TVorfahrenSpiegelQuelle)
  public
    Restore: Integer;
    procedure Oeffne(ANummer: Integer); override;
    function LesePerson(ANummer: Integer): TSpiegelPerson; override;
    function LeseVerbindung(ANummer, APartner: Integer;
      out AVerbindung: TSpiegelVerbindung): Boolean; override;
    procedure Positioniere(ANummer: Integer); override;
  end;

  TNachfahrenQuelle = class(TNachfahrenSpiegelQuelle)
  public
    MitVerbindung: Boolean;
    Restore: Integer;
    procedure Oeffne(ANummer: Integer); override;
    function LesePerson(ANummer: Integer): TGrafikPersonStammdaten; override;
    function LeseVerbindungen(ANummer: Integer): TNachfSpiegelVerbindungen; override;
    function LeseKinder(ANummer: Integer;
      const AGeschlecht: AnsiString): TGrafikKinder; override;
    procedure Schliesse(ANummer: Integer); override;
  end;

procedure TVorfahrenQuelle.Oeffne(ANummer: Integer);
begin
  if ANummer = 0 then ;
end;

function TVorfahrenQuelle.LesePerson(ANummer: Integer): TSpiegelPerson;
begin
  Result := Default(TSpiegelPerson);
  Result.Nummer := ANummer;
  Result.ID := StringOfChar(AnsiChar('I'), 70) + UTF8String('ä');
  if ANummer = 1 then
  begin
    Result.Vater := 2;
    Result.Mutter := 3;
  end;
  if ANummer = 3 then Result.Geschlecht := 'w'
  else Result.Geschlecht := 'm';
end;

function TVorfahrenQuelle.LeseVerbindung(ANummer, APartner: Integer;
  out AVerbindung: TSpiegelVerbindung): Boolean;
begin
  AVerbindung := Default(TSpiegelVerbindung);
  Result := (ANummer = 3) and (APartner = 2);
  AVerbindung.Art := 'Eheschliessung';
  AVerbindung.SaJahr := '1900';
  AVerbindung.SaOrt := StringOfChar(AnsiChar('A'), 65) + UTF8String('ö');
end;

procedure TVorfahrenQuelle.Positioniere(ANummer: Integer);
begin
  Restore := ANummer;
end;

procedure TNachfahrenQuelle.Oeffne(ANummer: Integer);
begin
  if ANummer = 0 then ;
end;

function TNachfahrenQuelle.LesePerson(ANummer: Integer): TGrafikPersonStammdaten;
begin
  Result := Default(TGrafikPersonStammdaten);
  Result.Nummer := ANummer;
  Result.Geschlecht := 'M';
end;

function TNachfahrenQuelle.LeseVerbindungen(
  ANummer: Integer): TNachfSpiegelVerbindungen;
begin
  if ANummer = 0 then ;
  Result := nil;
  if MitVerbindung then
  begin
    SetLength(Result, 1);
    Result[0].Partner := 2;
    Result[0].Ereignis.SaJahr := '1900';
    Result[0].Ereignis.SaOrt := StringOfChar(AnsiChar('B'), 65) + UTF8String('ü');
  end;
end;

function TNachfahrenQuelle.LeseKinder(ANummer: Integer;
  const AGeschlecht: AnsiString): TGrafikKinder;
begin
  if (ANummer = 0) and (AGeschlecht = '') then ;
  Result := nil;
end;

procedure TNachfahrenQuelle.Schliesse(ANummer: Integer);
begin
  Restore := ANummer;
end;

procedure TGrafikSpiegelTests.VorfahrenTexteUndWiederverwendung;
var
  Quelle: TVorfahrenQuelle;
  Zustand: TGrafikSpiegelZustand;
begin
  Zustand := Default(TGrafikSpiegelZustand);
  New(Zustand.Personen);
  Quelle := TVorfahrenQuelle.Create;
  try
    ErmittleVorfahrenSpiegelInSitzung(Quelle, Zustand, 1, 2, 1);
    AssertEquals(StringOfChar(AnsiChar('I'), 70) + UTF8String('ä'),
      string(Zustand.Personen^[0].ID));
    AssertEquals('W', string(Zustand.Personen^[2].Geschlecht));
    AssertTrue(Pos(StringOfChar(AnsiChar('A'), 65) + UTF8String('ö'),
      string(Zustand.Personen^[1].Verbindungstext)) > 0);
    AssertEquals(1, Quelle.Restore);
    ErmittleVorfahrenSpiegelInSitzung(Quelle, Zustand, 1, 1, 1);
    AssertEquals('', string(Zustand.Personen^[1].Verbindungstext));
    AssertEquals('', string(Zustand.Personen^[2].ID));
  finally
    Quelle.Free;
    Dispose(Zustand.Personen);
  end;
end;

procedure TGrafikSpiegelTests.NachfahrenTexteUndWiederverwendung;
var
  Quelle: TNachfahrenQuelle;
  Zustand: TGrafikSpiegelZustand;
  Generationen, Personen: Integer;
begin
  Zustand := Default(TGrafikSpiegelZustand);
  New(Zustand.Knoten);
  Quelle := TNachfahrenQuelle.Create;
  try
    Quelle.MitVerbindung := True;
    ErmittleNachfahrenSpiegelInSitzung(Quelle, Zustand, 1, 1, Generationen, Personen);
    AssertEquals(2, Personen);
    AssertEquals('W', string(Zustand.Knoten^[2].Geschlecht));
    AssertTrue(Pos(StringOfChar(AnsiChar('B'), 65) + UTF8String('ü'),
      string(Zustand.Knoten^[2].Verbindungstext)) > 0);
    AssertEquals(1, Quelle.Restore);
    Quelle.MitVerbindung := False;
    ErmittleNachfahrenSpiegelInSitzung(Quelle, Zustand, 1, 1, Generationen, Personen);
    AssertEquals(1, Personen);
    AssertEquals('', string(Zustand.Knoten^[2].Verbindungstext));
  finally
    Quelle.Free;
    Dispose(Zustand.Knoten);
  end;
end;

initialization
  RegisterTest(TGrafikSpiegelTests);
end.
