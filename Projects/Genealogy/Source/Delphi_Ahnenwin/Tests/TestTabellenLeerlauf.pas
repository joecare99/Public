unit TestTabellenLeerlauf;

interface

uses
  TestFramework, AHNTabellenLeerlauf;

type
  TTabellenLeerlaufTests = class(TTestCase)
  published
    procedure TestSchliessenNachZehnMinuten;
    procedure TestSchliessenNachEinerMinuteMinimiert;
    procedure TestWiederOeffnenZaehltNichtAlsAktivitaet;
    procedure TestProgrammarbeitVerhindertSchliessen;
    procedure TestProgrammarbeitImMinimiertModus;
    procedure TestProgrammarbeitZaehler;
  end;

implementation

procedure TTabellenLeerlaufTests.TestSchliessenNachZehnMinuten;
var
  L: TTabellenLeerlauf;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(1000);
    CheckFalse(L.SollSchliessen(1000 + TabellenLeerlaufZeitMs - 1,
      False, False, 0));
    Check(L.SollSchliessen(1000 + TabellenLeerlaufZeitMs, False, False, 0));
  finally
    L.Free;
  end;
end;

procedure TTabellenLeerlaufTests.TestSchliessenNachEinerMinuteMinimiert;
var
  L: TTabellenLeerlauf;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(1000);
    CheckFalse(L.SollSchliessen(5000, True, False, 0));
    CheckFalse(L.SollSchliessen(5000 + TabellenLeerlaufMinimiertMs - 1,
      True, False, 0));
    Check(L.SollSchliessen(5000 + TabellenLeerlaufMinimiertMs,
      True, False, 0));
  finally
    L.Free;
  end;
end;

procedure TTabellenLeerlaufTests.TestWiederOeffnenZaehltNichtAlsAktivitaet;
var
  L: TTabellenLeerlauf;
  Aktiv: Cardinal;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(0);
    Check(L.SollSchliessen(TabellenLeerlaufZeitMs, False, False, 0));
    L.AlsGeschlossenMarkieren;
    CheckFalse(L.SollSchliessen(TabellenLeerlaufZeitMs + 5000,
      False, False, 0));

    { Die naechste echte Eingabe oeffnet und setzt den Leerlauf neu. }
    Aktiv := TabellenLeerlaufZeitMs + 1000;
    L.BenutzerAktivitaet(Aktiv);
    L.AlsOffenMarkieren;
    CheckFalse(L.SollSchliessen(Aktiv + TabellenLeerlaufZeitMs - 1,
      False, False, 0));
    Check(L.SollSchliessen(Aktiv + TabellenLeerlaufZeitMs,
      False, False, 0));
  finally
    L.Free;
  end;
end;

procedure TTabellenLeerlaufTests.TestProgrammarbeitVerhindertSchliessen;
var
  L: TTabellenLeerlauf;
  Ende: Cardinal;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(0);
    Ende := TabellenLeerlaufZeitMs + 5000;
    CheckFalse(L.SollSchliessen(Ende, False, True, Ende));
    CheckFalse(L.SollSchliessen(Ende + 1, False, False, Ende));
    CheckFalse(L.SollSchliessen(Ende + TabellenLeerlaufZeitMs - 1,
      False, False, Ende));
    Check(L.SollSchliessen(Ende + TabellenLeerlaufZeitMs,
      False, False, Ende));
  finally
    L.Free;
  end;
end;

procedure TTabellenLeerlaufTests.TestProgrammarbeitImMinimiertModus;
var
  L: TTabellenLeerlauf;
  Ende: Cardinal;
begin
  L := TTabellenLeerlauf.Create(TabellenLeerlaufZeitMs,
    TabellenLeerlaufMinimiertMs);
  try
    L.Starte(0);
    CheckFalse(L.SollSchliessen(1000, True, False, 0));
    Ende := 90000;
    CheckFalse(L.SollSchliessen(Ende, True, True, Ende));
    CheckFalse(L.SollSchliessen(Ende + TabellenLeerlaufMinimiertMs - 1,
      True, False, Ende));
    Check(L.SollSchliessen(Ende + TabellenLeerlaufMinimiertMs,
      True, False, Ende));
  finally
    L.Free;
  end;
end;

procedure TTabellenLeerlaufTests.TestProgrammarbeitZaehler;
begin
  CheckFalse(ProgrammarbeitAktiv);
  BeginneProgrammarbeit;
  try
    Check(ProgrammarbeitAktiv);
    BeginneProgrammarbeit;
    try
      Check(ProgrammarbeitAktiv);
    finally
      BeendeProgrammarbeit;
    end;
    Check(ProgrammarbeitAktiv);
  finally
    BeendeProgrammarbeit;
  end;
  CheckFalse(ProgrammarbeitAktiv);
end;

initialization
  RegisterTest(TTabellenLeerlaufTests.Suite);
end.
