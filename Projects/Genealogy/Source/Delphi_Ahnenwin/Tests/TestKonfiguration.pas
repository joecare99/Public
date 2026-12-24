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
    FEigeneDatei: string;
    procedure SchreibeDatensatz(const ADatei, AWert: string);
    function LeseBytes(const ADatei: string): AnsiString;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestLiestGueltigeOriginaldateiNurLesend;
    procedure TestFehlendeDateiWirdNichtAngelegt;
    procedure TestUngueltigeDateienBleibenUnveraendert;
    procedure TestSchreibgeschuetzteOriginaldateiBleibtUnveraendert;
    procedure TestTitelAendernSchreibtNurEigeneDatei;
    procedure TestUnveraenderterTitelSchreibtKeineDatei;
    procedure TestUngueltigeEigeneDateiNutztOriginal;
    procedure TestMandantenSindGetrennt;
  end;

implementation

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
  RemoveDir(FVerzeichnis);
  inherited;
end;

procedure TKonfigurationTests.SchreibeDatensatz(const ADatei, AWert: string);
var
  Datei: TFileStream;
  Datensatz: string[32];
begin
  FillChar(Datensatz, SizeOf(Datensatz), 0);
  Datensatz := Copy(AWert, 1, 32);
  Datei := TFileStream.Create(ADatei, fmCreate);
  try
    Datei.WriteBuffer(Datensatz, SizeOf(Datensatz));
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

procedure TKonfigurationTests.TestFehlendeDateiWirdNichtAngelegt;
begin
  CheckEquals('Mein Fenster', LadeFenstertitel(FVerzeichnis, 'Mein Fenster'));
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Mein Fenster', 'Mein Fenster');
  Check(not FileExists(FDatei), 'Fehlende par.cfg darf nicht angelegt werden');
  Check(not FileExists(FEigeneDatei), 'Ungeaenderter Titel erzeugt keine Datei');
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Mein Fenster', 'Neuer Titel');
  Check(not FileExists(FDatei), 'Auch eine Titelaenderung legt keine par.cfg an');
  CheckEquals('Neuer Titel', LadeFenstertitel(FVerzeichnis, 'Mein Fenster'));
end;

procedure TKonfigurationTests.TestUngueltigeDateienBleibenUnveraendert;
var
  Datei: TFileStream;
  Vorher: AnsiString;
  I: Integer;
begin
  for I := 0 to 2 do
  begin
    Datei := TFileStream.Create(FDatei, fmCreate);
    try
      case I of
        1: Datei.WriteBuffer('kurz', 4);
        2: Datei.WriteBuffer('123456789012345678901234567890123', 33);
      end;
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
begin
  SchreibeDatensatz(FDatei, 'Original');
  Vorher := LeseBytes(FDatei);
  CheckEquals(0, FileSetAttr(FDatei, faReadOnly));
  CheckEquals('Original', LadeFenstertitel(FVerzeichnis, ProgrammName));
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Original', 'Neuer Titel');
  CheckEquals(string(Vorher), string(LeseBytes(FDatei)));
  CheckEquals('Neuer Titel', LadeFenstertitel(FVerzeichnis, ProgrammName));
end;

procedure TKonfigurationTests.TestTitelAendernSchreibtNurEigeneDatei;
var
  Datei: TFileStream;
  Vorher: AnsiString;
  LangTitel: string;
begin
  SchreibeDatensatz(FDatei, 'Original');
  Datei := TFileStream.Create(FDatei, fmOpenReadWrite);
  try
    Datei.Seek(0, soFromEnd);
    Datei.WriteBuffer('unbekannter Zusatz', 18);
  finally
    Datei.Free;
  end;
  Vorher := LeseBytes(FDatei);
  LangTitel := '1234567890123456789012345678901234567890';
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Original', LangTitel);
  CheckEquals(string(Vorher), string(LeseBytes(FDatei)),
    'par.cfg einschliesslich unbekannter Zusatzdaten bleibt bytegleich');
  CheckEquals(33, Length(LeseBytes(FEigeneDatei)));
  CheckEquals(Copy(LangTitel, 1, 32), LadeFenstertitel(FVerzeichnis, ProgrammName));
end;

procedure TKonfigurationTests.TestUnveraenderterTitelSchreibtKeineDatei;
var
  Vorher: AnsiString;
begin
  SchreibeDatensatz(FEigeneDatei, 'Eigener Titel');
  Vorher := LeseBytes(FEigeneDatei);
  SpeichereFenstertitelBeiAenderung(FVerzeichnis, 'Eigener Titel', 'Eigener Titel');
  CheckEquals(string(Vorher), string(LeseBytes(FEigeneDatei)));
  Check(not FileExists(FDatei));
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
    Check(not FileExists(IncludeTrailingPathDelimiter(ZweiterPfad) + 'par.cfg'));
  finally
    RemoveDir(ZweiterPfad);
  end;
end;

initialization
  RegisterTest(TKonfigurationTests.Suite);
end.
