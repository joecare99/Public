unit TestStart;

{-------------------------------------------------------------------------------
  TestStart - DUnit cases for the once-only data directory resolution of B3.2.

  The cases call the pure function DatenVerzeichnisAufloesen, so no process
  argument, INI file or working directory of the test runner has to be
  changed. The AWD.DB marker files are created in throw-away directories
  below the system temp directory and removed again in TearDown.
-------------------------------------------------------------------------------}

interface

uses
  TestFramework, SysUtils, Classes, Windows, AHNStart;

type
  TStartTests = class(TTestCase)
  private
    FBase: string;
    FExeDir: string;
    FStartDir: string;
    procedure Markierung(const Verzeichnis: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestRangfolgeArgument;
    procedure TestRangfolgeIni;
    procedure TestRangfolgeExeMitAwdDb;
    procedure TestRangfolgeStartMitAwdDb;
    procedure TestRangfolgeFallbackExe;
    procedure TestLeerzeichenImIniWert;
    procedure TestRelativeAngabe;
    procedure TestFehlermeldungMitPfad;
    procedure TestVorbereitenAendertCwdNicht;
    procedure TestBilderverzeichnisVorbereiten;
    procedure TestDateidatumOderNull;
  end;

implementation

function TempBasis: string;
var
  buf: array[0..MAX_PATH] of Char;
begin
  GetTempPath(Length(buf), buf);
  Result := IncludeTrailingPathDelimiter(string(buf));
end;

procedure TStartTests.SetUp;
begin
  inherited;
  FBase := TempBasis + 'AHNWin_B32\';
  FExeDir := FBase + 'App\';
  FStartDir := FBase + 'Start mit Leerzeichen\';
  ForceDirectories(FExeDir);
  ForceDirectories(FStartDir);
end;

procedure TStartTests.TearDown;
begin
  SysUtils.DeleteFile(FExeDir + 'AWD.DB');
  SysUtils.DeleteFile(FStartDir + 'AWD.DB');
  RemoveDir(FExeDir);
  RemoveDir(FStartDir);
  RemoveDir(FBase);
  inherited;
end;

procedure TStartTests.Markierung(const Verzeichnis: string);
var
  f: TFileStream;
begin
  f := TFileStream.Create(Verzeichnis + 'AWD.DB', fmCreate);
  f.Free;
end;

procedure TStartTests.TestBilderverzeichnisVorbereiten;
var
  Fehler: Boolean;
begin
  try
    BilderverzeichnisVorbereiten(FExeDir);
    Check(DirectoryExists(FExeDir + 'Bilder'));
    BilderverzeichnisVorbereiten(FExeDir);
    Fehler := False;
    try
      BilderverzeichnisVorbereiten(FBase + 'Fehlt\');
    except
      on E: Exception do
        Fehler := E.Message = 'Verzeichnis Bilder kann nicht erstellt werden';
    end;
    Check(Fehler, 'Fehlender Elternordner meldet den bisherigen Fehler');
  finally
    RemoveDir(FExeDir + 'Bilder');
  end;
end;

procedure TStartTests.TestDateidatumOderNull;
var
  Datei: TFileStream;
begin
  Check(DateidatumOderNull(FExeDir + 'fehlt.db') = 0);
  Markierung(FExeDir);
  Check(DateidatumOderNull(FExeDir + 'AWD.DB') =
    FileDateToDateTime(FileAge(FExeDir + 'AWD.DB')));
  Datei := TFileStream.Create(FExeDir + 'AWD.DB', fmOpenReadWrite or fmShareExclusive);
  Datei.Free;
end;

procedure TStartTests.TestRangfolgeArgument;
var
  p: string;
begin
  Markierung(FExeDir);
  Markierung(FStartDir);
  p := DatenVerzeichnisAufloesen(FExeDir + 'AHNWIN51.exe', FBase + 'Arg',
    FBase + 'Ini', FStartDir);
  CheckEquals(FBase + 'Arg\', p, 'Argument schlaegt INI, EXE und CWD');
end;

procedure TStartTests.TestRangfolgeIni;
var
  p: string;
begin
  Markierung(FExeDir);
  Markierung(FStartDir);
  p := DatenVerzeichnisAufloesen(FExeDir + 'AHNWIN51.exe', '',
    FBase + 'Ini', FStartDir);
  CheckEquals(FBase + 'Ini\', p, 'INI schlaegt EXE und CWD');
end;

procedure TStartTests.TestRangfolgeExeMitAwdDb;
var
  p: string;
begin
  Markierung(FExeDir);
  Markierung(FStartDir);
  p := DatenVerzeichnisAufloesen(FExeDir + 'AHNWIN51.exe', '', '', FStartDir);
  CheckEquals(FExeDir, p, 'EXE-Verzeichnis schlaegt CWD');
end;

procedure TStartTests.TestRangfolgeStartMitAwdDb;
var
  p: string;
begin
  Markierung(FStartDir);
  p := DatenVerzeichnisAufloesen(FExeDir + 'AHNWIN51.exe', '', '', FStartDir);
  CheckEquals(FStartDir, p, 'CWD mit AWD.DB schlaegt EXE-Fallback');
end;

procedure TStartTests.TestRangfolgeFallbackExe;
var
  p, msg: string;
begin
  p := DatenVerzeichnisAufloesen(FExeDir + 'AHNWIN51.exe', '', '', FStartDir);
  CheckEquals(FExeDir, p, 'ohne AWD.DB bleibt das EXE-Verzeichnis');
  msg := DatenVerzeichnisFehler(p);
  Check(Pos(FExeDir, msg) > 0, 'Fehlermeldung nennt den verwendeten Pfad: ' + msg);
end;

procedure TStartTests.TestLeerzeichenImIniWert;
var
  p: string;
begin
  p := DatenVerzeichnisAufloesen(FExeDir + 'AHNWIN51.exe', '',
    '  ' + FBase + 'Daten mit Leerzeichen  ', FStartDir);
  CheckEquals(FBase + 'Daten mit Leerzeichen\', p,
    'INI-Wert wird getrimmt, Leerzeichen im Pfad bleiben erhalten');
end;

procedure TStartTests.TestRelativeAngabe;
var
  p: string;
begin
  p := DatenVerzeichnisAufloesen(FExeDir + 'AHNWIN51.exe', 'Daten', '', FStartDir);
  CheckEquals(FStartDir + 'Daten\', p,
    'relative Angabe bezieht sich auf das geerbte Startverzeichnis');
end;

procedure TStartTests.TestFehlermeldungMitPfad;
var
  msg: string;
begin
  msg := DatenVerzeichnisFehler(FStartDir);
  Check(Pos(FStartDir, msg) > 0, 'Meldung enthaelt ' + FStartDir + ': ' + msg);
end;

procedure TStartTests.TestVorbereitenAendertCwdNicht;
var
  vorher, nachher: string;
begin
  { B3.4: the start-up call only resolves and validates. A missing AWD.DB
    next to the test runner is irrelevant here, only the CWD matters. }
  vorher := GetCurrentDir;
  try
    DatenpfadVorbereiten;
  except
    on E: Exception do ;
  end;
  nachher := GetCurrentDir;
  CheckEquals(vorher, nachher,
    'DatenpfadVorbereiten darf den Prozess-CWD nicht aendern');
end;

initialization
  RegisterTest(TStartTests.Suite);
end.
