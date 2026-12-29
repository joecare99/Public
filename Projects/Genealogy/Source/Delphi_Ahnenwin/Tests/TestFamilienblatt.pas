unit TestFamilienblatt;

{ E1-Paarlauf 2026-12-09 (Familienblatt HTML):
  Original und Rekonstruktion erzeugten auf frischen Kopien von
  AHNENWIN_Test2 unterschiedliche fambl.htm-Dateien (1100 vs. 1180 Byte).
  Das Original (IDR Unit1.pas 005F5A6E..005F5AD0) ruft ucase auch im
  CheckBox9=false-Zweig und haengt kein zusaetzliches Leerzeichen an;
  005F60AF und 005F661E gaten Taufpaten (CheckBox4) und Kommentar
  (CheckBox3). Die Rekonstruktion hatte beides weggelassen.

  Ausgabe-Tests pruefen die Namenszeile; ein Quelltext-Gate prueft weiterhin
  die verbliebenen Optionen. Der Paarlauf ist in docs/Restplan.md dokumentiert. }

interface

uses
  TestFramework, Classes, SysUtils, Windows, AHNFamilienblattHTML, AHNFamilienblattVertrag,
  AHNProgrammUIStrings;

type
  TFamilienblattTests = class(TTestCase)
  published
    procedure TestFamilienblattHtmlOriginaltreue;
    procedure TestEheHtmlZeilen;
    procedure TestElternEheHtmlZeilen;
    procedure TestAdoptivelternHtmlZeile;
    procedure TestPersonKopfHtmlZeile;
    procedure TestLebensdatenHtmlZeilen;
    procedure TestPersonZusatzUndKommentarHtml;
    procedure TestVerwandtenKopfHtml;
    procedure TestDokumentRahmenHtml;
    procedure TestVerwandtenLebensdatenHtml;
    procedure TestVerwandtenEhePraefix;
    procedure TestVerwandtenEhepartner;
    procedure TestVerwandtenEhenLauf;
    procedure TestVerwandtenAdoptionenHtml;
  end;

implementation

type
  TFamilienblattOrtProbe = class
    Aktionen: string;
    procedure Vorbereiten(AArt: TFamilienblattOrtAktion; const AOrt: string);
  end;
  TFamilienblattEhenProbe = class
    Aktiv: Boolean;
    Position, LeseAufrufe: Integer;
    function Beginnen: Boolean;
    function Lesen(out AEhe: TFamilienblattEheDaten;
      out APartner: TFamilienblattEhepartner): Boolean;
    procedure Weiter;
  end;

function TFamilienblattEhenProbe.Beginnen: Boolean;
begin
  Position := 0;
  Result := Aktiv;
end;

function TFamilienblattEhenProbe.Lesen(out AEhe: TFamilienblattEheDaten;
  out APartner: TFamilienblattEhepartner): Boolean;
begin
  Inc(LeseAufrufe);
  Result := Position < 2;
  if not Result then Exit;
  AEhe.Verbindung := 'Ehes';
  APartner.Gefunden := True;
  APartner.Partner.Name := 'partner' + IntToStr(Position + 1);
  APartner.Vater.Vorhanden := False;
  APartner.Mutter.Vorhanden := False;
end;

procedure TFamilienblattEhenProbe.Weiter;
begin
  Inc(Position);
end;

procedure TFamilienblattOrtProbe.Vorbereiten(AArt: TFamilienblattOrtAktion;
  const AOrt: string);
begin
  Aktionen := Aktionen + IntToStr(Ord(AArt)) + ':' + AOrt + ';';
end;

procedure TFamilienblattTests.TestVerwandtenEhenLauf;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Ehen: TFamilienblattEhenProbe;
  Orte: TFamilienblattOrtProbe;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  Ehen := TFamilienblattEhenProbe.Create;
  Orte := TFamilienblattOrtProbe.Create;
  try
    Ehen.Aktiv := True;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattVerwandtenEhen(Datei, Ehen.Beginnen, Ehen.Lesen,
        Ehen.Weiter, Orte.Vorbereiten);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(2, Zeilen.Count);
    CheckEquals('oo : PARTNER1 <BR>', Zeilen[0]);
    CheckEquals('oo : PARTNER2 <BR>', Zeilen[1]);
    CheckEquals(2, Ehen.Position);
    CheckEquals(3, Ehen.LeseAufrufe);
    Ehen.Aktiv := False;
    Ehen.LeseAufrufe := 0;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattVerwandtenEhen(Datei, Ehen.Beginnen, Ehen.Lesen,
        Ehen.Weiter, Orte.Vorbereiten);
    finally
      CloseFile(Datei);
    end;
    CheckEquals(0, Ehen.LeseAufrufe);
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(0, Zeilen.Count);
  finally
    Orte.Free;
    Ehen.Free;
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestVerwandtenAdoptionenHtml;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Eltern: TFamilienblattAdoptivEltern;
  Kinder: TFamilienblattAdoptivPersonen;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  try
    Eltern.Vater.Vorhanden := True; Eltern.Vater.Name := 'Vater';
    Eltern.Vater.Vornamen := 'Hans'; Eltern.Vater.Beruf := 'Bauer';
    Eltern.Mutter.Vorhanden := True; Eltern.Mutter.Name := 'Mutter';
    Eltern.Mutter.Vornamen := 'Anna'; Eltern.Mutter.Beruf := '';
    SetLength(Kinder, 2);
    Kinder[0].Name := 'Kind1'; Kinder[0].Vornamen := 'A';
    Kinder[1].Name := 'Kind2'; Kinder[1].Vornamen := 'B'; Kinder[1].Beruf := 'Arzt';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      Check(SchreibeFamilienblattVerwandtenAdoptiveltern(Datei, Eltern));
      Check(SchreibeFamilienblattAdoptivkinder(Datei, Kinder));
      Eltern.Vater.Vorhanden := False;
      Check(not SchreibeFamilienblattVerwandtenAdoptiveltern(Datei, Eltern));
      SetLength(Kinder, 0);
      Check(not SchreibeFamilienblattAdoptivkinder(Datei, Kinder));
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(2, Zeilen.Count);
    CheckEquals('adoptiert von Vater Hans, Bauer und Mutter Anna<BR>', Zeilen[0]);
    CheckEquals('adoptierte: Kind1 A; Kind2 B, Arzt<BR>', Zeilen[1]);
  finally
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestVerwandtenEhePraefix;
var
  Daten: TFamilienblattEheDaten;
begin
  Daten.Verbindung := 'Eheschliessung';
  Daten.SaTag := '1'; Daten.SaMonat := '2'; Daten.SaJahr := '1901'; Daten.SaOrt := 'A';
  Daten.HTag := '3'; Daten.HMonat := '4'; Daten.HJahr := '1902'; Daten.HOrt := 'B';
  CheckEquals('oo (S) 1.2.1901 A: ', FamilienblattVerwandtenEhePraefix(Daten));
  Daten.SaJahr := ''; Daten.SaOrt := '';
  CheckEquals('oo 3.4.1902 B ', FamilienblattVerwandtenEhePraefix(Daten));
  Daten.Verbindung := 'andere';
  CheckEquals('o-o 3.4.1902 B: ', FamilienblattVerwandtenEhePraefix(Daten));
  Daten.HJahr := ''; Daten.HOrt := '';
  CheckEquals('o-o  : ', FamilienblattVerwandtenEhePraefix(Daten));
  Daten.Verbindung := 'Ehes';
  CheckEquals('oo : ', FamilienblattVerwandtenEhePraefix(Daten));
  Daten.Verbindung := 'HK';
  Daten.HJahr := '1902';
  CheckEquals('o-o 3.4.1902 : ', FamilienblattVerwandtenEhePraefix(Daten));
end;

procedure TFamilienblattTests.TestVerwandtenEhepartner;
var
  Daten: TFamilienblattEhepartner;
  Probe: TFamilienblattOrtProbe;
begin
  Probe := TFamilienblattOrtProbe.Create;
  try
    Daten.Gefunden := True;
    Daten.Partner.Name := 'partner'; Daten.Partner.Vornamen := 'Hans';
    Daten.Partner.Beruf := 'Bauer';
    Daten.Vater.Vorhanden := True; Daten.Vater.Name := 'vater';
    Daten.Vater.Vornamen := 'Karl'; Daten.Vater.Beruf := 'Schmied';
    Daten.Mutter.Vorhanden := True; Daten.Mutter.Name := 'mutter';
    Daten.Mutter.Vornamen := ' Anna '; Daten.Mutter.Beruf := '';
    Daten.Leben.Gebtag := '1'; Daten.Leben.Gebmonat := '2';
    Daten.Leben.Gebjahr := '1900'; Daten.Leben.Gebort := 'A';
    Daten.Leben.Tauftag := '3'; Daten.Leben.Taufmonat := '4';
    Daten.Leben.Taufjahr := '1900'; Daten.Leben.Taufort := 'B';
    Daten.Leben.Sttag := '5'; Daten.Leben.Stmonat := '6';
    Daten.Leben.Stjahr := '1980'; Daten.Leben.Stort := 'C';
    CheckEquals('PARTNER Hans, Bauer &ltVATER Karl, Schmied/MUTTER Anna&gt' +
      ' * 1.2.1900 A ~ 3.4.1900 B + 5.6.1980 C',
      FamilienblattVerwandtenEhepartner(Daten, Probe.Vorbereiten));
    CheckEquals('2:C;', Probe.Aktionen);
    Daten.Leben.Gebjahr := ''; Daten.Leben.Gebort := '';
    Daten.Leben.Taufjahr := ''; Daten.Leben.Taufort := '';
    Daten.Leben.Stjahr := ''; Daten.Leben.Stort := '';
    Daten.Mutter.Vorhanden := False;
    CheckEquals('PARTNER Hans, Bauer &ltVATER Karl, Schmied/&gt;',
      FamilienblattVerwandtenEhepartner(Daten, Probe.Vorbereiten));
    Daten.Vater.Vorhanden := False;
    Daten.Mutter.Vorhanden := True;
    CheckEquals('PARTNER Hans, Bauer/MUTTER Anna&gt',
      FamilienblattVerwandtenEhepartner(Daten, Probe.Vorbereiten));
    Daten.Gefunden := False;
    Daten.Mutter.Vorhanden := False;
    CheckEquals('', FamilienblattVerwandtenEhepartner(Daten, Probe.Vorbereiten));
  finally
    Probe.Free;
  end;
end;

procedure TFamilienblattTests.TestVerwandtenLebensdatenHtml;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Daten: TFamilienblattLebensdaten;
  Optionen: TFamilienblattLebensOptionen;
  Probe: TFamilienblattOrtProbe;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  Probe := TFamilienblattOrtProbe.Create;
  try
    Daten.Gebtag := '1'; Daten.Gebmonat := '2'; Daten.Gebjahr := '1900';
    Daten.Gebort := 'A'; Daten.Gebquelle := 'Q1';
    Daten.Tauftag := '3'; Daten.Taufmonat := '4'; Daten.Taufjahr := '1900';
    Daten.Taufort := 'B'; Daten.Taufquelle := 'Q2'; Daten.Taufpaten := 'Pate';
    Daten.Sttag := '5'; Daten.Stmonat := '6'; Daten.Stjahr := '1980';
    Daten.Stort := 'C'; Daten.Stquelle := 'Q3';
    Daten.Todesursache := 'Ursache'; Daten.Alter := '80';
    Daten.Begtag := '7'; Daten.Begmonat := '8'; Daten.Begjahr := '1980';
    Daten.Begort := 'D'; Daten.Begquelle := 'Q4'; Daten.Lebensort := 'Wohnort';
    Optionen.Quellen := True; Optionen.Taufpaten := True;
    Optionen.Todesursachen := True; Optionen.SterbeAlter := True;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattVerwandtenLebensdaten(Datei, Daten, Optionen, Probe.Vorbereiten);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals('0:A;1:B;2:C;3:D;', Probe.Aktionen);
    CheckEquals(6, Zeilen.Count);
    CheckEquals('              * 1.2.1900 A [Q1]<BR>', Zeilen[0]);
    CheckEquals('              ~ 3.4.1900 B [Q2]<BR>', Zeilen[1]);
    CheckEquals('                 Taufpate(n): Pate<BR>', Zeilen[2]);
    CheckEquals('              + 5.6.1980 C (Ursache) (80) [Q3]<BR>', Zeilen[3]);
    CheckEquals('              # 7.8.1980 D [Q4]<BR>', Zeilen[4]);
    CheckEquals('              Lebt(e) in Wohnort<BR>', Zeilen[5]);
    Daten.Gebjahr := ''; Daten.Gebort := '';
    Daten.Taufjahr := ''; Daten.Taufort := '';
    Daten.Stquelle := ' '; Daten.Alter := ' ';
    Optionen.Taufpaten := False;
    Probe.Aktionen := '';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattVerwandtenLebensdaten(Datei, Daten, Optionen, Probe.Vorbereiten);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals('2:C;3:D;', Probe.Aktionen);
    CheckEquals(3, Zeilen.Count);
    CheckEquals('              + 5.6.1980 C (Ursache) ( )<BR>', Zeilen[0]);
  finally
    Probe.Free;
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestDokumentRahmenHtml;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  try
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattDokumentKopf(Datei, 'C:\Daten\');
      SchreibeFamilienblattDokumentFuss(Datei, '01.02.2003');
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(11, Zeilen.Count);
    CheckEquals('<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.0//EN//">', Zeilen[0]);
    CheckEquals('<link rel="stylesheet" href="C:\Daten\style.css" type="text/css">', Zeilen[1]);
    CheckEquals('<!--Converted from ' + ProgrammName + ' (2013) by ' +
      ProgrammAutor + '-->', Zeilen[2]);
    CheckEquals('<HTML>', Zeilen[3]);
    CheckEquals('<BODY>', Zeilen[4]);
    CheckEquals('<B>Familienblatt</B><HR>', Zeilen[5]);
    CheckEquals('<BR><BR><BR>', Zeilen[6]);
    CheckEquals('<HR>', Zeilen[7]);
    CheckEquals(ProgrammName + ' / 01.02.2003', Zeilen[8]);
    CheckEquals('</BODY>', Zeilen[9]);
    CheckEquals('</HTML>', Zeilen[10]);
  finally
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestVerwandtenKopfHtml;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Daten: TFamilienblattVerwandtenKopf;
  Optionen: TFamilienblattVerwandtenOptionen;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  try
    Daten.Nummer := 7; Daten.Name := 'Mueller'; Daten.Vornamen := 'Hans';
    Daten.Religion := 'ev.'; Daten.ID := '42'; Daten.Quelle := 'Quelle';
    Daten.Schreibweisen := '  Meier  '; Daten.Beruf := 'Bauer'; Daten.Hausname := 'Hof';
    Optionen.Religion := True; Optionen.ID := True; Optionen.Datensatznummer := True;
    Optionen.Quellen := True; Optionen.Schreibweisen := True;
    Optionen.Beruf := True; Optionen.Hausname := True;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattVerwandtenKopf(Datei, '    Vater : ', Daten, Optionen);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(7, Zeilen.Count);
    CheckEquals('<DL><DT>', Zeilen[0]);
    CheckEquals('    Vater : <b>MUELLER Hans (DS 7), ev. (ID: 42)</B><BR>', Zeilen[1]);
    CheckEquals('</DT><DD>', Zeilen[2]);
    CheckEquals('Qu.: Quelle<BR>', Zeilen[3]);
    CheckEquals('Schreibweisen: Meier<BR>', Zeilen[4]);
    CheckEquals('              Bauer<BR>', Zeilen[5]);
    CheckEquals('              Hof<BR>', Zeilen[6]);
    Optionen.Religion := False; Optionen.ID := False; Optionen.Datensatznummer := False;
    Optionen.Quellen := False; Optionen.Schreibweisen := False;
    Optionen.Beruf := False; Optionen.Hausname := False;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattVerwandtenKopf(Datei, '', Daten, Optionen);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(3, Zeilen.Count);
    CheckEquals('<b>MUELLER Hans</B><BR>', Zeilen[1]);
  finally
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestPersonZusatzUndKommentarHtml;
const
  Kommentar = '!Titel: A&B<X>'#13#10'!UID: abc'#13#10 +
    '\!Sichtbar'#13#10'Zweite Zeile';
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen, Kommentarzeilen: TStringList;
  Daten: TFamilienblattPersonZusatz;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  Kommentarzeilen := TStringList.Create;
  try
    Daten.Quelle := 'Quelle';
    Daten.Schreibweisen := '  Meier  ';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattPersonZusatz(Datei, Daten, True, True);
      SchreibeFamilienblattKommentar(Datei, Kommentar, True, False, True);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(5, Zeilen.Count);
    CheckEquals('Qu.: Quelle<BR>', Zeilen[0]);
    CheckEquals('Schreibweisen: Meier<BR>', Zeilen[1]);
    CheckEquals('Titel: A&amp;B&lt;X&gt;<BR>UID: abc<BR>', Zeilen[2]);
    CheckEquals('!Sichtbar<BR>', Zeilen[3]);
    CheckEquals('Zweite Zeile<BR>', Zeilen[4]);
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattPersonZusatz(Datei, Daten, False, False);
      SchreibeFamilienblattKommentar(Datei, Kommentar, False, False, False);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(1, Zeilen.Count);
    CheckEquals('Titel: A&amp;B&lt;X&gt;<BR>', Zeilen[0]);
    Kommentarzeilen.Add('Erste <Zeile>');
    Kommentarzeilen.Add('');
    Kommentarzeilen.Add('Letzte & Zeile');
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattVerwandtenPersonenfelder(Datei, Kommentar, True, False);
      SchreibeFamilienblattKommentarzeilen(Datei, Kommentarzeilen);
      SchreibeFamilienblattVerwandtenPersonenfelder(Datei, '', False, False);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(4, Zeilen.Count);
    CheckEquals('              Titel: A&amp;B&lt;X&gt;<BR>UID: abc<BR>', Zeilen[0]);
    CheckEquals('Erste <Zeile><BR>', Zeilen[1]);
    CheckEquals('<BR>', Zeilen[2]);
    CheckEquals('Letzte & Zeile<BR>', Zeilen[3]);
  finally
    Kommentarzeilen.Free;
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestLebensdatenHtmlZeilen;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Daten: TFamilienblattLebensdaten;
  Optionen: TFamilienblattLebensOptionen;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  try
    Daten.Gebtag := '1'; Daten.Gebmonat := '2'; Daten.Gebjahr := '1900';
    Daten.Gebort := 'A'; Daten.Gebquelle := 'Q1';
    Daten.Tauftag := '3'; Daten.Taufmonat := '4'; Daten.Taufjahr := '1900';
    Daten.Taufort := 'B'; Daten.Taufquelle := 'Q2'; Daten.Taufpaten := 'Pate';
    Daten.Sttag := '5'; Daten.Stmonat := '6'; Daten.Stjahr := '1980';
    Daten.Stort := 'C'; Daten.Stquelle := 'Q3';
    Daten.Todesursache := 'Ursache'; Daten.Alter := '80';
    Daten.Begtag := '7'; Daten.Begmonat := '8'; Daten.Begjahr := '1980';
    Daten.Begort := 'D'; Daten.Begquelle := 'Q4'; Daten.Lebensort := 'Wohnort';
    Optionen.Quellen := True; Optionen.Taufpaten := True;
    Optionen.Todesursachen := True; Optionen.SterbeAlter := True;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattLebensdaten(Datei, Daten, Optionen);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(6, Zeilen.Count);
    CheckEquals('* 1.2.1900 A [Q1]<BR>', Zeilen[0]);
    CheckEquals('~ 3.4.1900 B [Q2]<BR>', Zeilen[1]);
    CheckEquals('   Taufpate(n): Pate<BR>', Zeilen[2]);
    CheckEquals('+ 5.6.1980 C (Ursache) (80) [Q3]<BR>', Zeilen[3]);
    CheckEquals('# 7.8.1980 D [Q4]<BR>', Zeilen[4]);
    CheckEquals('Lebt(e) in Wohnort<BR>', Zeilen[5]);
    Optionen.Quellen := False; Optionen.Taufpaten := False;
    Optionen.Todesursachen := False; Optionen.SterbeAlter := False;
    Daten.Gebjahr := ''; Daten.Gebort := '';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattLebensdaten(Datei, Daten, Optionen);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(4, Zeilen.Count);
    CheckEquals('~ 3.4.1900 B<BR>', Zeilen[0]);
    CheckEquals('+ 5.6.1980 C<BR>', Zeilen[1]);
  finally
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestPersonKopfHtmlZeile;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Daten: TFamilienblattPersonKopf;
  Optionen: TFamilienblattKopfOptionen;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  try
    Daten.Name := 'Mueller'; Daten.Vornamen := 'Hans'; Daten.ID := '42';
    Daten.Religion := 'ev.'; Daten.Beruf := 'Bauer'; Daten.Hausname := 'Hof';
    Daten.Geburtsjahr := '1900'; Daten.Sterbejahr := '1980';
    Optionen.ID := True; Optionen.Religion := True; Optionen.Beruf := True;
    Optionen.Hausname := True; Optionen.Datensatznummer := True;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattPersonKopf(Datei, 7, Daten, Optionen);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals('<small><B>MUELLER Hans (DS 7), ev. (ID: 42), Bauer, Hof (1900 - 1980)</B><HR>',
      Zeilen[0]);
    Optionen.ID := False; Optionen.Religion := False; Optionen.Beruf := False;
    Optionen.Hausname := False; Optionen.Datensatznummer := False;
    Daten.Geburtsjahr := '';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattPersonKopf(Datei, 7, Daten, Optionen);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals('<small><B>MUELLER Hans ( - 1980)</B><HR>', Zeilen[0]);
    Daten.Geburtsjahr := '1900'; Daten.Sterbejahr := '';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattPersonKopf(Datei, 7, Daten, Optionen);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals('<small><B>MUELLER Hans (1900 - )</B><HR>', Zeilen[0]);
  finally
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestAdoptivelternHtmlZeile;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Daten: TFamilienblattAdoptivEltern;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  try
    Daten.Vater.Vorhanden := True;
    Daten.Vater.Name := 'Vater';
    Daten.Vater.Vornamen := 'Hans';
    Daten.Vater.Beruf := 'Bauer';
    Daten.Mutter.Vorhanden := True;
    Daten.Mutter.Name := 'Mutter';
    Daten.Mutter.Vornamen := 'Anna';
    Daten.Mutter.Beruf := ' ';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattAdoption(Datei, Daten);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(1, Zeilen.Count);
    CheckEquals('adoptiert von Vater Hans, Bauer und Mutter Anna<BR>', Zeilen[0]);
    Daten.Vater.Vorhanden := False;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattAdoption(Datei, Daten);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals('adoptiert von Mutter Anna<BR>', Zeilen[0]);
    Daten.Mutter.Vorhanden := False;
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattAdoption(Datei, Daten);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(0, Zeilen.Count);
  finally
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestElternEheHtmlZeilen;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Daten: TFamilienblattEheDaten;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  try
    Daten.Verbindung := 'Eheschliessung geschieden getrennt';
    Daten.HTag := '1'; Daten.HMonat := '2'; Daten.HJahr := '1901';
    Daten.HOrt := 'Ort'; Daten.HQuelle := 'Quelle';
    Daten.SchTag := '3'; Daten.SchMonat := '4'; Daten.SchJahr := '1902';
    Daten.SchOrt := 'Trennung';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattElternEhe(Datei, Daten, True);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(4, Zeilen.Count);
    CheckEquals('oo (S) 1.2.1901 Ort [Quelle]<BR>', Zeilen[0]);
    CheckEquals('oo 1901 Ort<BR>', Zeilen[1]);
    CheckEquals('o-o 3.4.1902 Trennung<BR>', Zeilen[2]);
    CheckEquals('o|o 3.4.1902 Trennung<BR>', Zeilen[3]);
    Daten.HTag := 'HK';
    Daten.HJahr := '';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattElternEhe(Datei, Daten, False);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(3, Zeilen.Count);
    CheckEquals('oo (K)  Ort<BR>', Zeilen[0]);
    Daten.Verbindung := 'andere';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattElternEhe(Datei, Daten, True);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(1, Zeilen.Count);
    CheckEquals('oo <BR>', Zeilen[0]);
  finally
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestEheHtmlZeilen;
var
  Verzeichnis, Dateiname: array[0..MAX_PATH] of Char;
  Datei: TextFile;
  Zeilen: TStringList;
  Daten: TFamilienblattEheDaten;
begin
  Check(GetTempPath(SizeOf(Verzeichnis), Verzeichnis) > 0);
  Check(GetTempFileName(Verzeichnis, 'ahn', 0, Dateiname) <> 0);
  Zeilen := TStringList.Create;
  try
    Daten.Verbindung := 'Ehes';
    Daten.SaTag := '1'; Daten.SaMonat := '2'; Daten.SaJahr := '1901';
    Daten.SaOrt := 'A'; Daten.SaQuelle := 'Q1'; Daten.SaTrauzeugen := 'T1';
    Daten.HTag := '3'; Daten.HMonat := '4'; Daten.HJahr := '1902';
    Daten.HOrt := 'B'; Daten.HQuelle := 'Q2'; Daten.HTrauzeugen := 'T2';
    Daten.SchTag := '5'; Daten.SchMonat := '6'; Daten.SchJahr := '1903';
    Daten.SchOrt := 'C'; Daten.SchQuelle := 'Q3';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattEhe(Datei, Daten, True, True);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(5, Zeilen.Count);
    CheckEquals('oo (S): 1.2.1901 A [Q1]<BR>', Zeilen[0]);
    CheckEquals('TZ: T1<BR>', Zeilen[1]);
    CheckEquals('oo 3.4.1902 B [Q2]<BR>', Zeilen[2]);
    CheckEquals('TZ: T2<BR>', Zeilen[3]);
    CheckEquals('o|o 5.6.1903 C [Q3]<BR>', Zeilen[4]);
    Daten.HTag := 'HK';
    Daten.HMonat := '';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattEhe(Datei, Daten, False, False);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals(3, Zeilen.Count);
    CheckEquals('oo (K) HK .1902 B<BR>', Zeilen[1]);
    Daten.Verbindung := 'andere';
    Daten.HTag := '3';
    Daten.HMonat := '4';
    AssignFile(Datei, Dateiname);
    Rewrite(Datei);
    try
      SchreibeFamilienblattEhe(Datei, Daten, False, False);
    finally
      CloseFile(Datei);
    end;
    Zeilen.LoadFromFile(Dateiname);
    CheckEquals('o-o 3.4.1902 B<BR>', Zeilen[1]);
  finally
    Zeilen.Free;
    Windows.DeleteFile(Dateiname);
  end;
end;

procedure TFamilienblattTests.TestFamilienblattHtmlOriginaltreue;
var
  lines: TStringList;
  src: string;
  i: Integer;
  cb3, cb4: Boolean;
  addr3: Boolean;
begin
  lines := TStringList.Create;
  try
    src := ExtractFilePath(ParamStr(0)) + '..\Views\AHNHauptfenster.pas';
    Check(FileExists(src), 'Quelldatei vorhanden: ' + src);
    if not FileExists(src) then
      Exit;
    lines.LoadFromFile(src);
    cb3 := False;
    cb4 := False;
    addr3 := False;
    for i := 0 to lines.Count - 1 do
    begin
      if Pos('Form17.chkTexte.Checked', lines[i]) > 0 then
        cb3 := True;
      if Pos('Form17.chkTaufpaten.Checked', lines[i]) > 0 then
        cb4 := True;
      if Pos('005F661E', lines[i]) > 0 then addr3 := True;
    end;
    Check(cb3, 'Kommentarzeilen sind an CheckBox3 (Text(e)) gebunden');
    Check(cb4, 'Taufpaten-Zeile ist an CheckBox4 gebunden');
    Check(addr3, 'historischer Adresskommentar 005F661E bleibt erhalten');
  finally
    lines.Free;
  end;
end;

initialization
  RegisterTest(TFamilienblattTests.Suite);
end.
