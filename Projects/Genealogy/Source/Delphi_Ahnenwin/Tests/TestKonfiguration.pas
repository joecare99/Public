unit TestKonfiguration;

interface

uses
  TestFramework, SysUtils, Classes, Windows, AHNKonfiguration,
  AHNProgrammUIStrings;

type
  TKonfigurationTests = class(TTestCase)
  private
    FVerzeichnis: string;
    FDatei: string;
    procedure SchreibeDatensatz(const AWert: string);
    function Dateigroesse: Int64;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestLiestGueltigen33ByteDatensatz;
    procedure TestLeereDateiBehaeltFallback;
    procedure TestKurzeDateiBehaeltFallback;
    procedure TestFehlendeDateiWirdMit33ByteDefaultAngelegt;
    procedure TestSchreibenBegrenztAuf33ByteDatensatz;
  end;

implementation

procedure TKonfigurationTests.SetUp;
begin
  inherited;
  FVerzeichnis := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHNWin_ParCfg_' + IntToStr(GetTickCount) + '\';
  if not ForceDirectories(FVerzeichnis) then
    raise Exception.Create('Kann Testverzeichnis nicht anlegen: ' + FVerzeichnis);
  FDatei := FVerzeichnis + 'par.cfg';
end;

procedure TKonfigurationTests.TearDown;
begin
  if FileExists(FDatei) then
    SysUtils.DeleteFile(FDatei);
  RemoveDir(FVerzeichnis);
  inherited;
end;

function TKonfigurationTests.Dateigroesse: Int64;
var
  Datei: TFileStream;
begin
  Datei := TFileStream.Create(FDatei, fmOpenRead or fmShareDenyNone);
  try
    Result := Datei.Size;
  finally
    Datei.Free;
  end;
end;

procedure TKonfigurationTests.SchreibeDatensatz(const AWert: string);
var
  Datei: TFileStream;
  Datensatz: string[32];
begin
  Datensatz := Copy(AWert, 1, 32);
  Datei := TFileStream.Create(FDatei, fmCreate);
  try
    Datei.WriteBuffer(Datensatz, 33);
  finally
    Datei.Free;
  end;
end;

procedure TKonfigurationTests.TestLiestGueltigen33ByteDatensatz;
var
  Titel: string;
begin
  SchreibeDatensatz('Gespeicherter Fenstertitel');
  Titel := LadeFenstertitel(FDatei, ProgrammName);
  CheckEquals('Gespeicherter Fenstertitel', Titel);
  CheckEquals(Int64(33), Dateigroesse);
end;

procedure TKonfigurationTests.TestLeereDateiBehaeltFallback;
var
  Titel: string;
  Datei: TFileStream;
begin
  Datei := TFileStream.Create(FDatei, fmCreate);
  Datei.Free;
  Titel := LadeFenstertitel(FDatei, ProgrammName);
  CheckEquals(ProgrammName, Titel);
  CheckEquals(Int64(0), Dateigroesse);
end;

procedure TKonfigurationTests.TestKurzeDateiBehaeltFallback;
var
  Titel: string;
  Datei: TFileStream;
begin
  Datei := TFileStream.Create(FDatei, fmCreate);
  try
    Datei.WriteBuffer('12345678901234567890123456789012', 32);
  finally
    Datei.Free;
  end;
  Titel := LadeFenstertitel(FDatei, ProgrammName);
  CheckEquals(ProgrammName, Titel);
end;

procedure TKonfigurationTests.TestFehlendeDateiWirdMit33ByteDefaultAngelegt;
var
  Titel: string;
  Datei: TFileStream;
begin
  Titel := LadeFenstertitel(FDatei, 'Mein Fenster');
  Check(FileExists(FDatei), 'par.cfg wird angelegt');
  Datei := TFileStream.Create(FDatei, fmOpenRead);
  try
    CheckEquals(Int64(33), Int64(Datei.Size));
  finally
    Datei.Free;
  end;
  Titel := LadeFenstertitel(FDatei, 'anderer Wert');
  CheckEquals('Mein Fenster', Titel);
end;

procedure TKonfigurationTests.TestSchreibenBegrenztAuf33ByteDatensatz;
var
  Titel, LangTitel: string;
  Datei: TFileStream;
begin
  LangTitel := '1234567890123456789012345678901234567890';
  SpeichereFenstertitel(FDatei, LangTitel);
  Datei := TFileStream.Create(FDatei, fmOpenRead);
  try
    CheckEquals(Int64(33), Int64(Datei.Size));
  finally
    Datei.Free;
  end;
  Titel := LadeFenstertitel(FDatei, '');
  CheckEquals(Copy(LangTitel, 1, 32), Titel);
end;

initialization
  RegisterTest(TKonfigurationTests.Suite);
end.
