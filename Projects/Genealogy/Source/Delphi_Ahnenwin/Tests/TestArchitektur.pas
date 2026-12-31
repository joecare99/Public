unit TestArchitektur;

{ Architektur-Guardrail: BDE-Typen und -Units (DBTables, DBCommon, TTable,
  TQuery, TDatabase, TSession, TBatchMove) duerfen nur im Datenmodul
  vorkommen. Ausserhalb des Datenmoduls sind weder direkte Tabellenzugriffe
  noch Index-/FindKey-Zugriffe noch Verweise auf dessen Datenquellen erlaubt. }

interface

uses
  TestFramework, SysUtils, Classes;

type
  TArchitekturTests = class(TTestCase)
  published
    procedure TestNurDatenmodulKenntBde;
    procedure TestKeineIndexZugriffeAusserhalbDatenmodul;
    procedure TestKeineNeuenDirektenTabellenzugriffe;
    procedure TestKeineDatenquellenDesDatenmodulsAusserhalb;
  end;

implementation

const
  { Dateien mit noch bestehender direkter BDE-Abhaengigkeit. Nur abbauen,
    nicht erweitern. }
  ErlaubteBdeDateien: array[0..0] of string = (
    'Daten\AHNDatenmodul.pas');

  BdeBezeichner: array[0..6] of string = (
    'DBTABLES', 'DBCOMMON', 'TTABLE', 'TQUERY', 'TDATABASE', 'TSESSION',
    'TBATCHMOVE');

function ProjektWurzel: string;
begin
  Result := ExpandFileName(ExtractFilePath(ParamStr(0)) + '..\');
  if not FileExists(Result + 'AHNWIN51.dpr') then
    Result := ExpandFileName(GetCurrentDir + '\..\');
  Result := IncludeTrailingPathDelimiter(Result);
end;

function IstWortzeichen(C: Char): Boolean;
begin
  Result := C in ['A'..'Z', 'a'..'z', '0'..'9', '_'];
end;

function EnthaeltWort(const AText, AWort: string): Boolean;
var
  I, L: Integer;
  Gross: string;
  Wort: string;
begin
  Result := False;
  Gross := UpperCase(AText);
  Wort := UpperCase(AWort);
  L := Length(Wort);
  I := 1;
  while I <= Length(Gross) - L + 1 do
  begin
    if (Copy(Gross, I, L) = Wort) and
       ((I = 1) or not IstWortzeichen(Gross[I - 1])) and
       ((I + L > Length(Gross)) or not IstWortzeichen(Gross[I + L])) then
    begin
      Result := True;
      Exit;
    end;
    Inc(I);
  end;
end;

function CodeOhneKommentareUndStrings(const AText: string): string;
var
  I, N: Integer;
  C: Char;
  ImString: Boolean;
begin
  Result := '';
  I := 1;
  N := Length(AText);
  ImString := False;
  while I <= N do
  begin
    C := AText[I];
    if ImString then
    begin
      if C = '''' then
      begin
        if (I < N) and (AText[I + 1] = '''') then
          Inc(I)
        else
          ImString := False;
      end;
      Result := Result + ' ';
    end
    else if C = '''' then
    begin
      ImString := True;
      Result := Result + ' ';
    end
    else if (C = '/') and (I < N) and (AText[I + 1] = '/') then
    begin
      while (I <= N) and not (AText[I] in [#10, #13]) do
        Inc(I);
      Result := Result + ' ';
      Continue;
    end
    else if C = '{' then
    begin
      while (I <= N) and (AText[I] <> '}') do
        Inc(I);
      Result := Result + ' ';
    end
    else if (C = '(') and (I < N) and (AText[I + 1] = '*') then
    begin
      Inc(I, 2);
      while (I <= N) and not ((AText[I] = '*') and (I < N) and
        (AText[I + 1] = ')')) do
        Inc(I);
      Inc(I);
      Result := Result + ' ';
    end
    else
      Result := Result + C;
    Inc(I);
  end;
end;

function LeseDatei(const APfad: string): string;
var
  Stream: TFileStream;
  S: AnsiString;
begin
  Result := '';
  Stream := TFileStream.Create(APfad, fmOpenRead or fmShareDenyNone);
  try
    SetLength(S, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(S[1], Stream.Size);
    Result := S;
  finally
    Stream.Free;
  end;
end;

function DateiHatBdeAbhaengigkeit(const APfad: string): Boolean;
var
  Code: string;
  I: Integer;
begin
  Result := False;
  Code := CodeOhneKommentareUndStrings(LeseDatei(APfad));
  for I := Low(BdeBezeichner) to High(BdeBezeichner) do
    if EnthaeltWort(Code, BdeBezeichner[I]) then
    begin
      Result := True;
      Exit;
    end;
end;

function MethodeIstTabellenIndexZugriff(const AMethode: string): Boolean;
const
  Methoden: array[0..6] of string = (
    'INDEXNAME', 'FINDKEY', 'EMPTYTABLE', 'MASTERSOURCE', 'INDEXFIELDNAMES',
    'TABLENAME', 'INDEXDEFS');
var
  I: Integer;
begin
  Result := False;
  for I := Low(Methoden) to High(Methoden) do
    if SameText(AMethode, Methoden[I]) then
    begin
      Result := True;
      Exit;
    end;
end;

function DateiHatTabellenIndexZugriff(const APfad: string): Boolean;
var
  Code, Gross: string;
  I, N, Start: Integer;
  Methode: string;
begin
  Result := False;
  Code := CodeOhneKommentareUndStrings(LeseDatei(APfad));
  Gross := UpperCase(Code);
  I := 1;
  N := Length(Gross);
  while I <= N - 4 do
  begin
    if Copy(Gross, I, 4) = '.TBL' then
    begin
      Inc(I, 4);
      while (I <= N) and IstWortzeichen(Gross[I]) do
        Inc(I);
      if (I <= N) and (Gross[I] = '.') then
      begin
        Inc(I);
        Start := I;
        while (I <= N) and IstWortzeichen(Gross[I]) do
          Inc(I);
        Methode := Copy(Gross, Start, I - Start);
        if MethodeIstTabellenIndexZugriff(Methode) then
        begin
          Result := True;
          Exit;
        end;
      end;
    end
    else
      Inc(I);
  end;
end;

function DateiHatDirektenTabellenzugriff(const APfad: string): Boolean;
var
  Code, Gross: string;
  I, N: Integer;
begin
  Result := False;
  Code := CodeOhneKommentareUndStrings(LeseDatei(APfad));
  Gross := UpperCase(Code);
  I := 1;
  N := Length(Gross);
  while I <= N - 4 do
  begin
    if Copy(Gross, I, 4) = '.TBL' then
    begin
      Inc(I, 4);
      if (I <= N) and IstWortzeichen(Gross[I]) then
      begin
        Result := True;
        Exit;
      end;
    end
    else
      Inc(I);
  end;
end;

function IstErlaubt(const ARelativPfad: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := Low(ErlaubteBdeDateien) to High(ErlaubteBdeDateien) do
    if SameText(ErlaubteBdeDateien[I], ARelativPfad) then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TArchitekturTests.TestNurDatenmodulKenntBde;
const
  Ordner: array[0..9] of string = (
    'Views', 'ViewModels', 'Models', 'Daten', 'Dienste', 'Formatierung',
    'Ressourcen', 'Infrastruktur', 'Helfer', 'Vertraege');
var
  Wurzel, OrdnerPfad, Relativ, Verstoesse: string;
  Suche: TSearchRec;
  I: Integer;
  Gefunden: Boolean;
begin
  Wurzel := ProjektWurzel;
  Check(FileExists(Wurzel + 'AHNWIN51.dpr'), 'Projektwurzel gefunden');
  Verstoesse := '';

  { Programmdatei im Wurzelverzeichnis }
  if DateiHatBdeAbhaengigkeit(Wurzel + 'AHNWIN51.dpr') and
     not IstErlaubt('AHNWIN51.dpr') then
    Verstoesse := Verstoesse + 'AHNWIN51.dpr; ';

  for I := Low(Ordner) to High(Ordner) do
  begin
    OrdnerPfad := Wurzel + Ordner[I] + '\';
    if not DirectoryExists(OrdnerPfad) then Continue;
    if FindFirst(OrdnerPfad + '*.pas', faAnyFile, Suche) = 0 then
    try
      repeat
        if (Suche.Name = '.') or (Suche.Name = '..') then Continue;
        Relativ := Ordner[I] + '\' + Suche.Name;
        if SameText(Relativ, 'Daten\AHNDatenmodul.pas') then Continue;
        if DateiHatBdeAbhaengigkeit(OrdnerPfad + Suche.Name) and
           not IstErlaubt(Relativ) then
          Verstoesse := Verstoesse + Relativ + '; ';
      until FindNext(Suche) <> 0;
    finally
      FindClose(Suche);
    end;
  end;

  CheckEquals('', Verstoesse,
    'Neue BDE-Abhaengigkeit ausserhalb des Datenmoduls');

  { Die Allowlist muss aktuell sein: bereinigte Dateien austragen. }
  Verstoesse := '';
  for I := Low(ErlaubteBdeDateien) to High(ErlaubteBdeDateien) do
  begin
    if SameText(ErlaubteBdeDateien[I], 'Daten\AHNDatenmodul.pas') then
      Continue;
    Gefunden := FileExists(Wurzel + ErlaubteBdeDateien[I]) and
      DateiHatBdeAbhaengigkeit(Wurzel + ErlaubteBdeDateien[I]);
    if not Gefunden then
      Verstoesse := Verstoesse + ErlaubteBdeDateien[I] + '; ';
  end;
  CheckEquals('', Verstoesse,
    'Allowlist enthaelt bereinigte Dateien (bitte entfernen)');
end;

procedure TArchitekturTests.TestKeineIndexZugriffeAusserhalbDatenmodul;
const
  Ordner: array[0..9] of string = (
    'Views', 'ViewModels', 'Models', 'Daten', 'Dienste', 'Formatierung',
    'Ressourcen', 'Infrastruktur', 'Helfer', 'Vertraege');
var
  Wurzel, OrdnerPfad, Relativ, Verstoesse: string;
  Suche: TSearchRec;
  I: Integer;
begin
  Wurzel := ProjektWurzel;
  Check(FileExists(Wurzel + 'AHNWIN51.dpr'), 'Projektwurzel gefunden');
  Verstoesse := '';
  for I := Low(Ordner) to High(Ordner) do
  begin
    OrdnerPfad := Wurzel + Ordner[I] + '\';
    if not DirectoryExists(OrdnerPfad) then Continue;
    if FindFirst(OrdnerPfad + '*.pas', faAnyFile, Suche) = 0 then
    try
      repeat
        if (Suche.Name = '.') or (Suche.Name = '..') then Continue;
        Relativ := Ordner[I] + '\' + Suche.Name;
        if SameText(Relativ, 'Daten\AHNDatenmodul.pas') then Continue;
        if DateiHatTabellenIndexZugriff(OrdnerPfad + Suche.Name) then
          Verstoesse := Verstoesse + Relativ + '; ';
      until FindNext(Suche) <> 0;
    finally
      FindClose(Suche);
    end;
  end;
  CheckEquals('', Verstoesse,
    'Index-/FindKey-Zugriff auf Tabellen ausserhalb des Datenmoduls');
end;

procedure TArchitekturTests.TestKeineNeuenDirektenTabellenzugriffe;
const
  Ordner: array[0..9] of string = (
    'Views', 'ViewModels', 'Models', 'Daten', 'Dienste', 'Formatierung',
    'Ressourcen', 'Infrastruktur', 'Helfer', 'Vertraege');
var
  Wurzel, OrdnerPfad, Relativ, Verstoesse: string;
  Suche: TSearchRec;
  I: Integer;
begin
  Wurzel := ProjektWurzel;
  Check(FileExists(Wurzel + 'AHNWIN51.dpr'), 'Projektwurzel gefunden');
  Verstoesse := '';
  for I := Low(Ordner) to High(Ordner) do
  begin
    OrdnerPfad := Wurzel + Ordner[I] + '\';
    if not DirectoryExists(OrdnerPfad) then Continue;
    if FindFirst(OrdnerPfad + '*.pas', faAnyFile, Suche) = 0 then
    try
      repeat
        if (Suche.Name = '.') or (Suche.Name = '..') then Continue;
        Relativ := Ordner[I] + '\' + Suche.Name;
        if SameText(Relativ, 'Daten\AHNDatenmodul.pas') then Continue;
        if DateiHatDirektenTabellenzugriff(OrdnerPfad + Suche.Name) then
          Verstoesse := Verstoesse + Relativ + '; ';
      until FindNext(Suche) <> 0;
    finally
      FindClose(Suche);
    end;
  end;
  CheckEquals('', Verstoesse,
    'Neuer direkter Tabellenzugriff ausserhalb des Datenmoduls');
end;

procedure TArchitekturTests.TestKeineDatenquellenDesDatenmodulsAusserhalb;
const
  Ordner: array[0..9] of string = (
    'Views', 'ViewModels', 'Models', 'Daten', 'Dienste', 'Formatierung',
    'Ressourcen', 'Infrastruktur', 'Helfer', 'Vertraege');
var
  Wurzel, OrdnerPfad, Relativ, Verstoesse, Inhalt: string;
  Suche: TSearchRec;
  I: Integer;

  procedure PruefeDatei(const APfad, ARelativ: string);
  begin
    Inhalt := UpperCase(LeseDatei(APfad));
    if (Pos('DATAMODULE2.DSC', Inhalt) > 0) or
       (Pos('DATAMODULE2.TBL', Inhalt) > 0) or
       (Pos('DATAMODULE2.QRY', Inhalt) > 0) then
      Verstoesse := Verstoesse + ARelativ + '; ';
  end;

begin
  Wurzel := ProjektWurzel;
  Check(FileExists(Wurzel + 'AHNWIN51.dpr'), 'Projektwurzel gefunden');
  Verstoesse := '';
  for I := Low(Ordner) to High(Ordner) do
  begin
    OrdnerPfad := Wurzel + Ordner[I] + '\';
    if not DirectoryExists(OrdnerPfad) then Continue;
    if FindFirst(OrdnerPfad + '*.pas', faAnyFile, Suche) = 0 then
    try
      repeat
        if (Suche.Name = '.') or (Suche.Name = '..') then Continue;
        Relativ := Ordner[I] + '\' + Suche.Name;
        if SameText(Relativ, 'Daten\AHNDatenmodul.pas') then Continue;
        PruefeDatei(OrdnerPfad + Suche.Name, Relativ);
      until FindNext(Suche) <> 0;
    finally
      FindClose(Suche);
    end;
  end;
  OrdnerPfad := Wurzel + 'Forms\';
  if DirectoryExists(OrdnerPfad) and
     (FindFirst(OrdnerPfad + '*.dfm', faAnyFile, Suche) = 0) then
  try
    repeat
      if (Suche.Name = '.') or (Suche.Name = '..') then Continue;
      Relativ := 'Forms\' + Suche.Name;
      if SameText(Relativ, 'Forms\AHNDatenmodul.dfm') then Continue;
      PruefeDatei(OrdnerPfad + Suche.Name, Relativ);
    until FindNext(Suche) <> 0;
  finally
    FindClose(Suche);
  end;
  CheckEquals('', Verstoesse,
    'Datenquellen/-tabellen des Datenmoduls duerfen nur intern verwendet werden');
end;

initialization
  RegisterTest(TArchitekturTests.Suite);
end.
