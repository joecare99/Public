unit GoldenKontext;

{ W2: gemeinsamer Zustand und bytegenaue Hilfsfunktionen fuer den
  Golden-Integrationstest. Es wird absichtlich kein SHA-256 in Delphi
  benoetigt: der Test vergleicht die Bytes selbst und meldet die erste
  abweichende Position. Die SHA-256-Werte der Fixture stehen im
  Tests/Fixtures/M12/MANIFEST.md und werden von der Setup-Sequenz geprueft. }

interface

uses
  SysUtils, Classes;

var
  FixturePfad: string;
  TempDatenPfad: string;
  ZielDatei: string;
  ManifestVorher: TStringList;
  ManifestNachher: TStringList;
  ErsteAbweichungGolden: Integer;
  GoldenVergleichErgebnis: Boolean;
  SetupFehler: string;

function DateienGleich(const ADatei1, ADatei2: string;
  out AErsteAbweichung: Integer): Boolean;
function OrdnerManifest(const ADir: string): TStringList;
function ManifestGleich(AManifest1, AManifest2: TStringList;
  out AUnterschied: string): Boolean;
function DateiKopieren(const AQuelle, AZiel: string): Boolean;
function FixtureKopieren(const AQuelle, AZiel: string): Boolean;
function NeuerGoldenOrdner(const APraefix: string): string;

implementation

uses Windows;

function NeuerGoldenOrdner(const APraefix: string): string;
var
  I: Integer;
begin
  for I := 0 to 9999 do
  begin
    Result := APraefix + IntToStr(I);
    if CreateDirectory(PChar(Result), nil) then
    begin
      Result := IncludeTrailingPathDelimiter(Result);
      Exit;
    end;
    if GetLastError <> ERROR_ALREADY_EXISTS then
      RaiseLastOSError;
  end;
  raise Exception.Create('Kein freier Golden-Testordner verfuegbar');
end;

function Pruefsumme(const ADatei: string): string;
var
  stream: TFileStream;
  puffer: array[0..8191] of Byte;
  gelesen, i: Integer;
  h: LongWord;
begin
  h := 2166136261;
  stream := TFileStream.Create(ADatei, fmOpenRead or fmShareDenyNone);
  try
    repeat
      gelesen := stream.Read(puffer, SizeOf(puffer));
      for i := 0 to gelesen - 1 do
        h := (h xor LongWord(puffer[i])) * 16777619;
    until gelesen < SizeOf(puffer);
  finally
    stream.Free;
  end;
  Result := IntToHex(h, 8);
end;

function DateienGleich(const ADatei1, ADatei2: string;
  out AErsteAbweichung: Integer): Boolean;
var
  s1, s2: TFileStream;
  b1, b2: Byte;
  pos1: Integer;
begin
  Result := False;
  AErsteAbweichung := -1;
  if (not FileExists(ADatei1)) or (not FileExists(ADatei2)) then
    Exit;
  s1 := TFileStream.Create(ADatei1, fmOpenRead or fmShareDenyNone);
  s2 := TFileStream.Create(ADatei2, fmOpenRead or fmShareDenyNone);
  try
    if s1.Size <> s2.Size then
    begin
      AErsteAbweichung := 0;
      Exit;
    end;
    pos1 := 0;
    while pos1 < s1.Size do
    begin
      s1.ReadBuffer(b1, 1);
      s2.ReadBuffer(b2, 1);
      if b1 <> b2 then
      begin
        AErsteAbweichung := pos1;
        Exit;
      end;
      Inc(pos1);
    end;
    Result := True;
  finally
    s2.Free;
    s1.Free;
  end;
end;

function OrdnerManifest(const ADir: string): TStringList;
var
  suche: TSearchRec;
  name, pfad: string;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  if FindFirst(ADir + '*', faAnyFile, suche) = 0 then
  try
    repeat
      if (suche.Name = '.') or (suche.Name = '..') then
        Continue;
      { PDOXUSRS.NET ist die von der BDE verwaltete Netzdatei; ihr Inhalt
        haengt vom jeweiligen Temp-Pfad ab und ist kein Dateninhalt. }
      if SameText(suche.Name, 'PDOXUSRS.NET') then
        Continue;
      if (suche.Attr and faDirectory) <> 0 then
        Continue;
      name := suche.Name;
      pfad := ADir + name;
      Result.Add(AnsiLowerCase(name) + '|' + IntToStr(suche.Size) + '|' + Pruefsumme(pfad));
    until FindNext(suche) <> 0;
  finally
    SysUtils.FindClose(suche);
  end;
end;

function ManifestGleich(AManifest1, AManifest2: TStringList;
  out AUnterschied: string): Boolean;
var
  i: Integer;
begin
  AUnterschied := '';
  Result := False;
  if AManifest1.Count <> AManifest2.Count then
  begin
    AUnterschied := 'Dateianzahl ' + IntToStr(AManifest1.Count) +
      ' <> ' + IntToStr(AManifest2.Count);
    Exit;
  end;
  for i := 0 to AManifest1.Count - 1 do
    if AManifest1[i] <> AManifest2[i] then
    begin
      AUnterschied := 'Position ' + IntToStr(i) + ': ' + AManifest1[i] +
        ' <> ' + AManifest2[i];
      Exit;
    end;
  Result := True;
end;

function DateiKopieren(const AQuelle, AZiel: string): Boolean;
var
  quell, ziel: TFileStream;
begin
  Result := False;
  if not FileExists(AQuelle) then
    Exit;
  quell := TFileStream.Create(AQuelle, fmOpenRead or fmShareDenyNone);
  ziel := TFileStream.Create(AZiel, fmCreate);
  try
    ziel.CopyFrom(quell, 0);
    Result := True;
  finally
    ziel.Free;
    quell.Free;
  end;
end;

function FixtureKopieren(const AQuelle, AZiel: string): Boolean;
var
  suche: TSearchRec;
  name: string;
begin
  Result := False;
  if not DirectoryExists(AZiel) then
    if not ForceDirectories(AZiel) then
      Exit;
  if FindFirst(AQuelle + '*', faAnyFile, suche) = 0 then
  try
    repeat
      if (suche.Name = '.') or (suche.Name = '..') then
        Continue;
      if (suche.Attr and faDirectory) <> 0 then
        Continue;
      name := suche.Name;
      { Nur Datenstand; keine ausfuehrbaren Dateien und keine BDE-Netzdatei. }
      if (SameText(ExtractFileExt(name), '.exe')) or
         (SameText(ExtractFileExt(name), '.dll')) or
         (SameText(name, 'PDOXUSRS.NET')) or
         (SameText(name, 'MANIFEST.md')) then
        Continue;
      if not DateiKopieren(AQuelle + name, AZiel + name) then
        Exit;
    until FindNext(suche) <> 0;
  finally
    SysUtils.FindClose(suche);
  end;
  Result := True;
end;

initialization
  ManifestVorher := nil;
  ManifestNachher := nil;
  ErsteAbweichungGolden := -1;
  GoldenVergleichErgebnis := False;
  SetupFehler := '';

finalization
  ManifestVorher.Free;
  ManifestNachher.Free;

end.
