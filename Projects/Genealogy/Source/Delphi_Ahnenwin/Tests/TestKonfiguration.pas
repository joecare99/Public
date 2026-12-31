unit TestKonfiguration;

interface

uses
  TestFramework, SysUtils, Classes, Windows, AHNKonfiguration,
  AHNProgrammUIStrings, IniFiles;

type
  TKonfigurationTests = class(TTestCase)
  private
    FVerzeichnis: string;
    FDatei: string;
    FEigeneDatei: string;
    procedure SchreibeDatensatz(const ADatei, AWert: string;
      AMaxLaenge: Integer = 50);
    function LeseBytes(const ADatei: string): AnsiString;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestTextHintSchalter;
    procedure TestTabellenLeerlaufSchalter;
    procedure TestLiestGueltigeOriginaldateiNurLesend;
    procedure TestLiest50ZeichenAusOriginaldatei;
    procedure TestFehlendeDateiWirdBeiAenderungAngelegt;
    procedure TestUngueltigeDateienBleibenUnveraendert;
    procedure TestSchreibgeschuetzteOriginaldateiBleibtUnveraendert;
    procedure TestTitelAendernSchreibtParCfg;
    procedure TestUnveraenderterTitelSchreibtKeineDatei;
    procedure TestUngueltigeEigeneDateiNutztOriginal;
    procedure TestAlteEigeneTiteldateiBleibtLesbar;
    procedure TestMigrationErhaeltVorhandeneSicherung;
    procedure TestZwischenzeitlichGeaenderteTiteldateiBleibtErhalten;
    procedure TestFehlgeschlageneMigrationErhaeltBeideDateien;
    procedure TestMandantenSindGetrennt;
  end;

implementation

procedure TKonfigurationTests.TestTextHintSchalter;
var
  Dateiname: string;
  Ini: TIniFile;
begin
  Dateiname := FVerzeichnis + 'AHNWIN51.ini';
  Ini := TIniFile.Create(Dateiname);
  try
    LadeTextHintKonfiguration(Dateiname);
    Check(TextHintsAktiv, 'Ohne INI sind Platzhalter sichtbar');

    Ini.WriteString('Anzeige', 'TextHints', '0');
    LadeTextHintKonfiguration(Dateiname);
    Check(not TextHintsAktiv, '0 blendet Platzhalter aus');

    Ini.WriteString('Anzeige', 'TextHints', '1');
    LadeTextHintKonfiguration(Dateiname);
    Check(TextHintsAktiv, '1 blendet Platzhalter wieder ein');

    Ini.WriteString('Anzeige', 'TextHints', 'ungueltig');
    LadeTextHintKonfiguration(Dateiname);
    Check(TextHintsAktiv, 'Nur 0 blendet Platzhalter aus');

    Ini.DeleteKey('Anzeige', 'TextHints');
    LadeTextHintKonfiguration(Dateiname);
    Check(TextHintsAktiv, 'Ohne Eintrag sind Platzhalter sichtbar');
  finally
    Ini.Free;
    SysUtils.DeleteFile(Dateiname);
    LadeTextHintKonfiguration(Dateiname);
  end;
end;

procedure TKonfigurationTests.TestTabellenLeerlaufSchalter;
var
  Dateiname: string;
  Ini: TIniFile;
begin
  Dateiname := FVerzeichnis + 'AHNWIN51.ini';
  Ini := TIniFile.Create(Dateiname);
  try
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    Check(TabellenLeerlaufAktiv, 'Ohne INI ist Tabellen-Leerlauf aktiv');

    Ini.WriteString('Anzeige', 'TabellenLeerlauf', '0');
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    Check(not TabellenLeerlaufAktiv, '0 schaltet Tabellen-Leerlauf aus');

    Ini.WriteString('Anzeige', 'TabellenLeerlauf', '1');
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    Check(TabellenLeerlaufAktiv, '1 schaltet Tabellen-Leerlauf ein');

    Ini.WriteString('Anzeige', 'TabellenLeerlauf', 'ungueltig');
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    Check(TabellenLeerlaufAktiv, 'Nur 0 schaltet Tabellen-Leerlauf aus');

    Ini.DeleteKey('Anzeige', 'TabellenLeerlauf');
    LadeTabellenLeerlaufKonfiguration(Dateiname);
    Check(TabellenLeerlaufAktiv, 'Ohne Eintrag ist Tabellen-Leerlauf aktiv');
  finally
    Ini.Free;
    SysUtils.DeleteFile(Dateiname);
    LadeTabellenLeerlaufKonfiguration(Dateiname);
  end;
end;

procedure TKonfigurationTests.SetUp;
var
  I: Integer;
  Erzeugt: Boolean;
begin
  inherited;
  Erzeugt := False;
  for I := 0 to 9999 do
  begin
    FVerzeichnis := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
      'AHNWin_ParCfg_' + IntToStr(GetTickCount) + '_' + IntToStr(I);
    if CreateDirectory(PChar(FVerzeichnis), nil) then
    begin
      Erzeugt := True;
      Break;
    end;
    if GetLastError <> ERROR_ALREADY_EXISTS then RaiseLastOSError;
  end;
  if not Erzeugt then raise Exception.Create('Kein freies Testverzeichnis.');
  FVerzeichnis := IncludeTrailingPathDelimiter(FVerzeichnis);
  FDatei := FVerzeichnis + 'par.cfg';
  FEigeneDatei := FVerzeichnis + EigeneTiteldatei;
end;

procedure TKonfigurationTests.TearDown;
begin
  if FileExists(FDatei) then
  begin
    FileSetAttr(FDatei, 0);
    SysUtils.DeleteFile(FDatei);
  end;
  if FileExists(FEigeneDatei) then SysUtils.DeleteFile(FEigeneDatei);
  if FileExists(FEigeneDatei + '.bak') then SysUtils.DeleteFile(FEigeneDatei + '.bak');
  if FileExists(FEigeneDatei + '.bak1') then SysUtils.DeleteFile(FEigeneDatei + '.bak1');
  RemoveDir(FVerzeichnis);
  inherited;
end;

procedure TKonfigurationTests.SchreibeDatensatz(const ADatei, AWert: string;
  AMaxLaenge: Integer);
var
  Datei: TFileStream;
  Datensatz: string[50];
begin
  FillChar(Datensatz, SizeOf(Datensatz), 0);
  Datensatz := Copy(AWert, 1, AMaxLaenge);
  Datei := TFileStream.Create(ADatei, fmCreate);
  try
    Datei.WriteBuffer(Datensatz, AMaxLaenge + 1);
  finally
    Datei.Free;
  end;
end;

function TKonfigurationTests.LeseBytes(const ADatei: string): AnsiString;
var
  Datei: TFileStream;
begin
  Datei := TFileStream.Create(ADatei, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Datei.Size);
    if Datei.Size > 0 then Datei.ReadBuffer(Result[1], Datei.Size);
  finally
    Datei.Free;
  end;
end;

procedure TKonfigurationTests.TestLiestGueltigeOriginaldateiNurLesend;
var
  Vorher: AnsiString;
begin
  SchreibeDatensatz(FDatei, 'Gespeicherter Fenstertitel');
  Vorher := LeseBytes(FDatei);
  CheckEquals('Gespeicherter Fenstertitel', LadeFenstertitel(FVerzeichnis, ProgrammName));
  CheckEquals(string(Vorher), string(LeseBytes(FDatei)));
  Check(not FileExists(FEigeneDatei));
end;

procedure TKonfigurationTests.TestLiest50ZeichenAusOriginaldatei;
var
  Titel, Vorher: AnsiString;
  I: Integer;
begin
  for I := 32 to 50 do
    if I in [32, 33, 49, 50] then
    begin
      Titel := #196 + StringOfChar('a', I - 2) + #246;
      SchreibeDatensatz(FDatei, Titel);
      Vorher := LeseBytes(FDatei);
      CheckEquals(51, Length(Vorher));
      CheckEquals(string(Titel), LadeFenstertitel(FVerzeichnis, ProgrammName));
      CheckEquals(string(Vorher), string(LeseBytes(FDatei)));
    end;
  Check(not FileExists(FEigeneDatei));
end;

procedure TKonfigurationTests.TestFehlendeDateiWirdBeiAenderungAngelegt;
begin
  CheckEquals('Mein Fenster', LadeFenstertitel(FVerzeichnis, 'Mein Fenster'));
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Mein Fenster', 'Mein Fenster');
  Check(not FileExists(FDatei), 'Fehlende par.cfg darf nicht angelegt werden');
  Check(not FileExists(FEigeneDatei), 'Ungeaenderter Titel erzeugt keine Datei');
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Mein Fenster', 'Neuer Titel');
  Check(FileExists(FDatei), 'Titelaenderung legt par.cfg an');
  CheckEquals(51, Length(LeseBytes(FDatei)));
  CheckEquals('Neuer Titel', LadeFenstertitel(FVerzeichnis, 'Mein Fenster'));
end;

procedure TKonfigurationTests.TestUngueltigeDateienBleibenUnveraendert;
var
  Datei: TFileStream;
  Vorher: AnsiString;
  Inhalt: AnsiString;
  I: Integer;
begin
  for I := 0 to 4 do
  begin
    Datei := TFileStream.Create(FDatei, fmCreate);
    try
      Inhalt := '';
      case I of
        1: Inhalt := 'kurz';
        2: Inhalt := #6 + 'Titel!' + StringOfChar(#0, 26);
        3: Inhalt := #51 + StringOfChar('x', 50);
        4: Inhalt := #49 + StringOfChar('x', 49);
      end;
      if Inhalt <> '' then Datei.WriteBuffer(Inhalt[1], Length(Inhalt));
    finally
      Datei.Free;
    end;
    Vorher := LeseBytes(FDatei);
    CheckEquals(ProgrammName, LadeFenstertitel(FVerzeichnis, ProgrammName));
    SpeichereFenstertitelBeiAenderung(FVerzeichnis, ProgrammName, ProgrammName);
    CheckEquals(string(Vorher), string(LeseBytes(FDatei)));
    Check(not FileExists(FEigeneDatei));
  end;
end;

procedure TKonfigurationTests.TestSchreibgeschuetzteOriginaldateiBleibtUnveraendert;
var
  Vorher: AnsiString;
  Fehler: Boolean;
begin
  SchreibeDatensatz(FDatei, 'Original');
  Vorher := LeseBytes(FDatei);
  CheckEquals(0, FileSetAttr(FDatei, faReadOnly));
  CheckEquals('Original', LadeFenstertitel(FVerzeichnis, ProgrammName));
  Fehler := False;
  try
    SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Original', 'Neuer Titel');
  except
    on E: EOSError do Fehler := True;
  end;
  Check(Fehler, 'Schreibgeschuetzte par.cfg meldet den Fehler');
  CheckEquals(string(Vorher), string(LeseBytes(FDatei)));
  CheckEquals('Original', LadeFenstertitel(FVerzeichnis, ProgrammName));
end;

procedure TKonfigurationTests.TestTitelAendernSchreibtParCfg;
var
  LangTitel: string;
begin
  SchreibeDatensatz(FDatei, 'Original');
  LangTitel := '123456789012345678901234567890123456789012345678901234';
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Original', LangTitel);
  CheckEquals(51, Length(LeseBytes(FDatei)));
  CheckEquals(#50 + Copy(LangTitel, 1, 50), string(LeseBytes(FDatei)));
  Check(not FileExists(FEigeneDatei));
  CheckEquals(Copy(LangTitel, 1, 50), LadeFenstertitel(FVerzeichnis, ProgrammName));
end;

procedure TKonfigurationTests.TestUnveraenderterTitelSchreibtKeineDatei;
var
  Vorher: AnsiString;
begin
  SchreibeDatensatz(FDatei, 'Eigener Titel');
  Vorher := LeseBytes(FDatei);
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Eigener Titel', 'Eigener Titel');
  CheckEquals(string(Vorher), string(LeseBytes(FDatei)));
  Check(not FileExists(FEigeneDatei));
end;

procedure TKonfigurationTests.TestAlteEigeneTiteldateiBleibtLesbar;
var
  Vorher: AnsiString;
begin
  SchreibeDatensatz(FDatei, 'Original');
  SchreibeDatensatz(FEigeneDatei, 'Bisheriger eigener Titel', 32);
  Vorher := LeseBytes(FEigeneDatei);
  CheckEquals(33, Length(Vorher));
  CheckEquals('Bisheriger eigener Titel', LadeFenstertitel(FVerzeichnis, ProgrammName));
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Bisheriger eigener Titel',
    'Bisheriger eigener Titel');
  Check(not FileExists(FEigeneDatei));
  CheckEquals(string(Vorher), string(LeseBytes(FEigeneDatei + '.bak')));
  CheckEquals('Bisheriger eigener Titel', LadeFenstertitel(FVerzeichnis, ProgrammName));
  CheckEquals(51, Length(LeseBytes(FDatei)));
end;

procedure TKonfigurationTests.TestMigrationErhaeltVorhandeneSicherung;
var
  Vorher, AlteSicherung: AnsiString;
begin
  SchreibeDatensatz(FEigeneDatei + '.bak', 'Fruehere Sicherung', 32);
  AlteSicherung := LeseBytes(FEigeneDatei + '.bak');
  SchreibeDatensatz(FEigeneDatei, 'Aktueller Titel', 32);
  Vorher := LeseBytes(FEigeneDatei);
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Aktueller Titel', 'Neuer Titel');
  CheckEquals(string(Vorher), string(LeseBytes(FEigeneDatei + '.bak1')));
  CheckEquals('Neuer Titel', LadeFenstertitel(FVerzeichnis, ProgrammName));
  CheckEquals(string(AlteSicherung), string(LeseBytes(FEigeneDatei + '.bak')));
  SchreibeDatensatz(FDatei, 'Vom Original geaendert');
  CheckEquals('Vom Original geaendert', LadeFenstertitel(FVerzeichnis, ProgrammName));
end;

procedure TKonfigurationTests.TestZwischenzeitlichGeaenderteTiteldateiBleibtErhalten;
var
  Vorher: AnsiString;
  Fehler: Boolean;
begin
  SchreibeDatensatz(FDatei, 'Original');
  SchreibeDatensatz(FEigeneDatei, 'Anderer Titel');
  Vorher := LeseBytes(FDatei);
  Fehler := False;
  try
    SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Urspruenglicher Titel', 'Neu');
  except
    on E: Exception do Fehler := True;
  end;
  Check(Fehler);
  CheckEquals(string(Vorher), string(LeseBytes(FDatei)));
  Check(FileExists(FEigeneDatei));
end;

procedure TKonfigurationTests.TestFehlgeschlageneMigrationErhaeltBeideDateien;
var
  Original, Alt: AnsiString;
  Fehler: Boolean;
begin
  SchreibeDatensatz(FDatei, 'Original');
  SchreibeDatensatz(FEigeneDatei, 'Eigener Titel');
  Original := LeseBytes(FDatei);
  Alt := LeseBytes(FEigeneDatei);
  CheckEquals(0, FileSetAttr(FDatei, faReadOnly));
  Fehler := False;
  try
    SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Eigener Titel', 'Neuer Titel');
  except
    on E: EOSError do Fehler := True;
  end;
  Check(Fehler);
  CheckEquals(string(Original), string(LeseBytes(FDatei)));
  CheckEquals(string(Alt), string(LeseBytes(FEigeneDatei)));
  Check(not FileExists(FEigeneDatei + '.bak'));
end;

procedure TKonfigurationTests.TestUngueltigeEigeneDateiNutztOriginal;
var
  Datei: TFileStream;
begin
  SchreibeDatensatz(FDatei, 'Original');
  Datei := TFileStream.Create(FEigeneDatei, fmCreate);
  try
    Datei.WriteBuffer('kurz', 4);
  finally
    Datei.Free;
  end;
  CheckEquals('Original', LadeFenstertitel(FVerzeichnis, ProgrammName));
  CheckEquals('kurz', string(LeseBytes(FEigeneDatei)));
end;

procedure TKonfigurationTests.TestMandantenSindGetrennt;
var
  ZweiterPfad: string;
begin
  ZweiterPfad := FVerzeichnis + 'zweiter';
  Check(CreateDir(ZweiterPfad));
  try
    SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Standard', 'Erster');
    CheckEquals('Erster', LadeFenstertitel(FVerzeichnis, 'Standard'));
    CheckEquals('Standard', LadeFenstertitel(ZweiterPfad, 'Standard'));
    Check(FileExists(FDatei));
    Check(not FileExists(IncludeTrailingPathDelimiter(ZweiterPfad) + 'par.cfg'));
  finally
    RemoveDir(ZweiterPfad);
  end;
end;

initialization
  RegisterTest(TKonfigurationTests.Suite);
end.
