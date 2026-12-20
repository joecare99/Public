unit TestGedcomBaum;

interface

uses TestFramework;

type
  TGedcomBaumTests = class(TTestCase)
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestHierarchieUndObjektindex;
    procedure TestReferenzWirdNichtAlsTagGedeutet;
    procedure TestFortsetzungszeilenBleibenKinderDesWerts;
    procedure TestLevelSprungWirdGemeldet;
    procedure TestDoppelteKennungMitZeilennummer;
    procedure TestProtokollOriginalzeilenUndNummern;
    procedure TestProtokollBeiAbbruch;
    procedure TestFehlerprotokollBeiUngueltigemUtf8;
    {$IFDEF UNICODE}
    procedure TestUtf8BleibtImBaumUndModellUnicode;
    {$ENDIF}
  private
    FDatei, FLocalAppDataAlt: string;
    procedure Schreibe(const AText: string);
  end;

implementation

uses Windows, SysUtils, Classes, Contnrs, AHNGedcomBaum, AHNGedcomModell,
  AHNGedcomProtokoll;

function LeseBytes(const ADatei: string): AnsiString;
var S: TFileStream;
begin
  S := TFileStream.Create(ADatei, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, S.Size);
    if Length(Result) > 0 then S.ReadBuffer(Result[1], Length(Result));
  finally
    S.Free;
  end;
end;

procedure TGedcomBaumTests.TestProtokollOriginalzeilenUndNummern;
var
  D: TGedcomDokument;
  P: TGedcomProtokoll;
  Stream: TFileStream;
  Quelldaten, Log: AnsiString;
  Datei, Zweite: string;
begin
  Quelldaten := '0 HEAD'#13#10'1 CHAR UTF-8'#13#10'1 NOTE '#$F0#$9F#$8C#$8D#13#10 +
    '0 @I1@ INDI'#13#10'1 NAME Max /Test/'#13#10 +
    '1 _EXTRA '#$F0#$9F#$8C#$8D#13#10'2 CONT Text'#13#10 +
    '1 BIRT'#13#10'2 _FREMD unbekannt'#13#10 +
    '1 FAMC @FEHLT@'#13#10'0 TRLR'#13#10;
  Stream := TFileStream.Create(FDatei, fmCreate);
  try
    Stream.WriteBuffer(Quelldaten[1], Length(Quelldaten));
  finally
    Stream.Free;
  end;
  D := TGedcomDokument.Create;
  P := TGedcomProtokoll.Create;
  Datei := '';
  Zweite := '';
  try
    D.LadeDatei(FDatei);
    CheckEquals(4, D.Objekt('@I1@').Zeilennummer);
    CheckEquals(6, D.Objekt('@I1@').Kind('_EXTRA').Zeilennummer);
    P.PruefeDokument(D);
    Datei := P.Speichern(FDatei);
    Zweite := P.Speichern(FDatei);
    Check(Datei <> Zweite, 'Kein vorhandenes Protokoll ueberschreiben');
    Log := LeseBytes(Datei);
    Check(Copy(Log, 1, 3) = #$EF#$BB#$BF, 'UTF-8 BOM');
    Check(Pos('6: 1 _EXTRA '#$F0#$9F#$8C#$8D, Log) > 0,
      'Originales UTF-8 ausserhalb der ANSI-Codepage bewahren');
    if GetACP <> 65001 then
    begin
      Check(Pos('nicht in der lokalen Windows-Codepage dargestellt', Log) > 0,
        'Nicht darstellbare Zeichen melden');
      Check(Pos('3: 1 NOTE '#$F0#$9F#$8C#$8D, Log) > 0,
        'Auch nicht ausgewertete Unterstrukturen im Original protokollieren');
    end;
    Check(Pos('7: 2 CONT Text', Log) > 0, 'Unterstruktur mit Zeilennummer');
    Check(Pos('9: 2 _FREMD unbekannt', Log) > 0, 'Unbekanntes Unterfeld');
    Check(Pos('10: 1 FAMC @FEHLT@', Log) > 0, 'Nicht aufloesbarer Verweis');
  finally
    if Datei <> '' then DeleteFile(PChar(Datei));
    if Zweite <> '' then DeleteFile(PChar(Zweite));
    P.Free;
    D.Free;
  end;
end;

procedure TGedcomBaumTests.TestProtokollBeiAbbruch;
var
  P: TGedcomProtokoll;
  Datei: string;
  Log: AnsiString;
begin
  Schreibe('0 @I1@ INDI'#13#10#13#10'2 NAME Fehler'#13#10);
  P := TGedcomProtokoll.Create;
  Datei := '';
  try
    P.Abbruch('Zeile 3: Levelsprung');
    Datei := P.Speichern(FDatei);
    Log := LeseBytes(Datei);
    Check(Pos('IMPORT ABGEBROCHEN: Zeile 3: Levelsprung', Log) > 0);
    Check(Pos('3: 2 NAME Fehler', Log) > 0, 'Fehlerzeile nach Leerzeile');
    Check(Pos('bereits Daten veraendert', Log) > 0);
  finally
    if Datei <> '' then DeleteFile(PChar(Datei));
    P.Free;
  end;
end;

procedure TGedcomBaumTests.TestDoppelteKennungMitZeilennummer;
var D: TGedcomDokument;
begin
  Schreibe('0 @I1@ INDI'#13#10#13#10'0 @I1@ INDI'#13#10);
  D := TGedcomDokument.Create;
  try
    try
      D.LadeDatei(FDatei);
      Fail('Doppelte Kennung wurde akzeptiert.');
    except
      on E: EGedcomSyntax do Check(Pos('Zeile 3', E.Message) > 0);
    end;
  finally
    D.Free;
  end;
end;

procedure TGedcomBaumTests.TestFehlerprotokollBeiUngueltigemUtf8;
var
  P: TGedcomProtokoll;
  Quelle, Log: AnsiString;
  S: TFileStream;
  Datei: string;
begin
  Quelle := '0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
    '0 @I1@ INDI'#13#10'1 NOTE Fehler'#$FF#13#10;
  S := TFileStream.Create(FDatei, fmCreate);
  try
    S.WriteBuffer(Quelle[1], Length(Quelle));
  finally
    S.Free;
  end;
  P := TGedcomProtokoll.Create;
  Datei := '';
  try
    P.Abbruch('Ungueltige UTF-8-Kodierung');
    Datei := P.Speichern(FDatei);
    Log := LeseBytes(Datei);
    Check(Pos('4: 1 NOTE Fehler\xFF', Log) > 0,
      'Ungueltige Bytes fuer ein lesbares UTF-8-Protokoll kennzeichnen');
  finally
    if Datei <> '' then DeleteFile(PChar(Datei));
    P.Free;
  end;
end;

procedure TGedcomBaumTests.SetUp;
var
  Temp: array[0..MAX_PATH] of Char;
begin
  inherited SetUp;
  GetTempPath(Length(Temp), Temp);
  FLocalAppDataAlt := GetEnvironmentVariable('LOCALAPPDATA');
  SetEnvironmentVariable('LOCALAPPDATA', Temp);
  FDatei := IncludeTrailingPathDelimiter(Temp) +
    Format('ahn_gedcom_baum_%d.ged', [GetCurrentProcessId]);
end;

procedure TGedcomBaumTests.TearDown;
begin
  if FileExists(FDatei) then DeleteFile(PChar(FDatei));
  SetEnvironmentVariable('LOCALAPPDATA', PChar(FLocalAppDataAlt));
  inherited TearDown;
end;

procedure TGedcomBaumTests.Schreibe(const AText: string);
var
  S: TStringList;
begin
  S := TStringList.Create;
  try
    S.Text := AText;
    S.SaveToFile(FDatei);
  finally
    S.Free;
  end;
end;

{$IFDEF UNICODE}
procedure TGedcomBaumTests.TestUtf8BleibtImBaumUndModellUnicode;
var
  Bytes: AnsiString;
  Stream: TFileStream;
  D: TGedcomDokument;
  M: TGedcomModell;
begin
  Bytes := AnsiString('0 HEAD'#13#10'1 CHAR UTF-8'#13#10 +
    '0 @I1@ INDI'#13#10'1 NAME Max /'#$E6#$BC#$A2'/'#13#10 +
    '1 NOTE ' + #$E6#$BC#$A2 + #13#10'2 CONT ' + #$E6#$BC#$A2 +
    #13#10'0 TRLR'#13#10);
  Stream := TFileStream.Create(FDatei, fmCreate);
  try
    Stream.WriteBuffer(Bytes[1], Length(Bytes));
  finally
    Stream.Free;
  end;
  D := TGedcomDokument.Create;
  M := nil;
  try
    D.LadeDatei(FDatei);
    CheckEquals('Max /'#$6F22'/', D.Objekt('@I1@').WertVon('NAME'));
    M := TGedcomModell.Create(D);
    CheckEquals(#$6F22, M.Person('@I1@').Name);
    CheckEquals(#$6F22#13#10#$6F22,
      TGedcomNotiz(M.Person('@I1@').Notizen[0]).Text);
  finally
    M.Free;
    D.Free;
  end;
end;
{$ENDIF}

procedure TGedcomBaumTests.TestHierarchieUndObjektindex;
var
  D: TGedcomDokument;
  Person, Geburt, Datum: TGedcomKnoten;
  Personen: TObjectList;
begin
  Schreibe('0 @I1@ INDI'#13#10 +
    '1 NAME Max /Muster/'#13#10 +
    '1 BIRT'#13#10 +
    '2 DATE 1 JAN 1900'#13#10 +
    '2 PLAC Berlin'#13#10 +
    '0 @F1@ FAM'#13#10 +
    '1 HUSB @I1@'#13#10 +
    '0 TRLR'#13#10);
  D := TGedcomDokument.Create;
  Personen := nil;
  try
    D.LadeDatei(FDatei);
    Person := D.Objekt('@I1@');
    Check(Person <> nil);
    CheckEquals('INDI', Person.Tag);
    CheckEquals('@I1@', Person.Kennung);
    CheckEquals('Max /Muster/', Person.WertVon('NAME'));
    Geburt := Person.Kind('BIRT');
    Check(Geburt <> nil);
    Datum := Geburt.Kind('DATE');
    Check(Datum <> nil);
    CheckEquals(1, Geburt.Level);
    CheckEquals(2, Datum.Level);
    Check(Person = Datum.Eltern.Eltern);
    Personen := D.Objekte('INDI');
    CheckEquals(1, Personen.Count);
  finally
    Personen.Free;
    D.Free;
  end;
end;

procedure TGedcomBaumTests.TestReferenzWirdNichtAlsTagGedeutet;
var
  D: TGedcomDokument;
  Person: TGedcomKnoten;
begin
  Schreibe('0 @I1@ INDI'#13#10'1 FAMS @F1@'#13#10'0 @F1@ FAM'#13#10);
  D := TGedcomDokument.Create;
  try
    D.LadeDatei(FDatei);
    Person := D.Objekt('@I1@');
    CheckEquals('FAMS', Person.Kindelemente[0].Tag);
    CheckEquals('', Person.Kindelemente[0].Kennung);
    CheckEquals('@F1@', Person.Kindelemente[0].Wert);
  finally
    D.Free;
  end;
end;

procedure TGedcomBaumTests.TestFortsetzungszeilenBleibenKinderDesWerts;
var
  D: TGedcomDokument;
  Ereignis: TGedcomKnoten;
begin
  Schreibe('0 @I1@ INDI'#13#10'1 BIRT'#13#10 +
    '2 NOTE erster Teil'#13#10'3 CONT zweiter Teil'#13#10 +
    '3 CONC + dritter Teil'#13#10);
  D := TGedcomDokument.Create;
  try
    D.LadeDatei(FDatei);
    Ereignis := D.Objekt('@I1@').Kind('BIRT').Kind('NOTE');
    CheckEquals(2, Ereignis.KindAnzahl);
    CheckEquals('CONT', Ereignis.Kindelemente[0].Tag);
    CheckEquals('zweiter Teil', Ereignis.Kindelemente[0].Wert);
    CheckEquals('CONC', Ereignis.Kindelemente[1].Tag);
  finally
    D.Free;
  end;
end;

procedure TGedcomBaumTests.TestLevelSprungWirdGemeldet;
var
  D: TGedcomDokument;
begin
  Schreibe('0 @I1@ INDI'#13#10'2 NAME Max'#13#10);
  D := TGedcomDokument.Create;
  try
    try
      D.LadeDatei(FDatei);
      Fail('Ungültiger Level-Sprung wurde akzeptiert.');
    except
      on E: EGedcomSyntax do Check(Pos('Zeile 2', E.Message) > 0);
    end;
  finally
    D.Free;
  end;
end;

initialization
  RegisterTest(TGedcomBaumTests.Suite);

end.
