unit AHNGedcomExportSchreiber;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, AHNGedcomExportVertrag;

type
  TGedcomAbsender = record
    Name, Vorname, PLZ, Ort, Telefon, Email: AnsiString;
  end;
  PGedcomExportDatei = ^TextFile;

  { Gemeinsame Ausgabeschnittstelle der GEDCOM-Schreiber. Produktion nutzt
    TGedcomStreamDatei (gepufferter TFileStream), Tests und Altaufrufer
    koennen weiterhin eine TextFile-Variable uebergeben. }
  TGedcomDatei = class
  public
    { Strukturierte Ausgabe: Level und Tag werden getrennt uebergeben,
      damit keine GEDCOM-Level in Textkonstanten kodiert werden muessen. }
    procedure Schreibe(ALevel: Integer; const ATag, AWert: AnsiString); overload;
    procedure Schreibe(ALevel: Integer; const ATag: AnsiString); overload;
    procedure SchreibeDatensatz(const AXref, ATag: AnsiString);
    procedure SchreibeZeile(const AText: AnsiString); virtual; abstract;
  end;

  TGedcomStreamDatei = class(TGedcomDatei)
  private
    FStream: TFileStream;
    FBuffer: AnsiString;
    FBufLen: Integer;
    FBufSize: Integer;
    procedure Flush;
  public
    constructor CreateDatei(const ADateiname: string;
      AKapazitaet: Integer = 262144);
    destructor Destroy; override;
    procedure Schliesse;
    procedure SchreibeZeile(const AText: AnsiString); override;
  end;

  TGedcomTextDatei = class(TGedcomDatei)
  private
    FDatei: PGedcomExportDatei;
  public
    constructor Create(var ADatei: TextFile);
    procedure SchreibeZeile(const AText: AnsiString); override;
  end;

  TGedcomFamilienverweisSchreiber = class
  private
    FDatei: TGedcomDatei;
    FOwnsDatei: Boolean;
  public
    constructor Create(var ADatei: TextFile); overload;
    constructor Create(ADatei: TGedcomDatei); overload;
    destructor Destroy; override;
    procedure Schreibe(AKind: Boolean; const ANummer: AnsiString);
  end;

// procedure SchreibeGedcomGefalteteZeile(var ADatei: TextFile;
//  const APraefix, AFortsetzung, AText: AnsiString; AUtf8: Boolean);
procedure SchreibeGedcomAbsender(ADatei: TGedcomDatei;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean) overload;
procedure SchreibeGedcomAbsender(var ADatei: TextFile;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean) overload;
procedure SchreibeGedcomKopf(ADatei: TGedcomDatei; const ADateiname: AnsiString;
  AAnsi, AUtf8, AUnicode: Boolean; var AAnsiFlag, AUtf8Flag, AWeiteresFlag: Integer) overload;
procedure SchreibeGedcomKopf(var ADatei: TextFile; const ADateiname: AnsiString;
  AAnsi, AUtf8, AUnicode: Boolean; var AAnsiFlag, AUtf8Flag, AWeiteresFlag: Integer) overload;
procedure SchreibeGedcomPersonKennung(ADatei: TGedcomDatei; ANummer: Integer) overload;
procedure SchreibeGedcomPersonKennung(var ADatei: TextFile; ANummer: Integer) overload;
procedure SchreibeGedcomPersonFelder(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomPersonFelder(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomPersonZusatzNotizen(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; var ANotizMerker: Integer;
  AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomPersonZusatzNotizen(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; var ANotizMerker: Integer;
  AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomKommentar(ADatei: TGedcomDatei; AZeilen: TStrings;
  var ANotizMerker, AIndex: Integer; AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomKommentar(var ADatei: TextFile; AZeilen: TStrings;
  var ANotizMerker, AIndex: Integer; AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomQuellenBemerkung(ADatei: TGedcomDatei;
  const AText: AnsiString; AUtf8: Boolean) overload;
procedure SchreibeGedcomQuellenBemerkung(var ADatei: TextFile;
  const AText: AnsiString; AUtf8: Boolean) overload;
procedure SchreibeGedcomQuelle(ADatei: TGedcomDatei;
  const AQuelle: TGedcomExportQuelle;
  AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomQuelle(var ADatei: TextFile;
  const AQuelle: TGedcomExportQuelle;
  AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomOrt(ADatei: TGedcomDatei; ANummer: Integer;
  const AOrt: TGedcomExportOrt; AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomOrt(var ADatei: TextFile; ANummer: Integer;
  const AOrt: TGedcomExportOrt; AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomWohnsitz(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomWohnsitz(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean) overload;
procedure SchreibeGedcomVorfahrenFamilienverweise(ADatei: TGedcomDatei;
  APaare, AKinder: TStrings; ALaufnummer: Integer) overload;
procedure SchreibeGedcomVorfahrenFamilienverweise(var ADatei: TextFile;
  APaare, AKinder: TStrings; ALaufnummer: Integer) overload;
procedure SchreibeGedcomVorfahrenFamilienkopf(ADatei: TGedcomDatei;
  const AEintrag: AnsiString) overload;
procedure SchreibeGedcomVorfahrenFamilienkopf(var ADatei: TextFile;
  const AEintrag: AnsiString) overload;
procedure SchreibeGedcomPaarFamilienkopf(ADatei: TGedcomDatei;
  const APaar: TGedcomExportPaar) overload;
procedure SchreibeGedcomPaarFamilienkopf(var ADatei: TextFile;
  const APaar: TGedcomExportPaar) overload;
function SchreibeGedcomPersonEreigniskopf(ADatei: TGedcomDatei;
  const AEreignis: TGedcomPersonEreignis;
  AErzwingen: Boolean = False): Boolean overload;
function SchreibeGedcomPersonEreigniskopf(var ADatei: TextFile;
  const AEreignis: TGedcomPersonEreignis;
  AErzwingen: Boolean = False): Boolean overload;
procedure SchreibeGedcomTaufpaten(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; AUtf8: Boolean) overload;
procedure SchreibeGedcomTaufpaten(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8: Boolean) overload;
procedure SchreibeGedcomTodesursache(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; AUtf8: Boolean) overload;
procedure SchreibeGedcomTodesursache(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8: Boolean) overload;
procedure SchreibeGedcomQuellenverweis(ADatei: TGedcomDatei;
  ASatznummer: Integer; APerson: Boolean) overload;
procedure SchreibeGedcomQuellenverweis(var ADatei: TextFile;
  ASatznummer: Integer; APerson: Boolean) overload;
procedure SchreibeGedcomEheStatus(ADatei: TGedcomDatei;
  const AVerbindung: AnsiString) overload;
procedure SchreibeGedcomEheStatus(var ADatei: TextFile;
  const AVerbindung: AnsiString) overload;
procedure SchreibeGedcomVorfahrenEheNotiz(ADatei: TGedcomDatei;
  const AVerbindung, AEintrag: AnsiString) overload;
procedure SchreibeGedcomVorfahrenEheNotiz(var ADatei: TextFile;
  const AVerbindung, AEintrag: AnsiString) overload;
function SchreibeGedcomVorfahrenFamilienEreignis(ADatei: TGedcomDatei;
  const AEreignis: TGedcomFamilienEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean overload;
function SchreibeGedcomVorfahrenFamilienEreignis(var ADatei: TextFile;
  const AEreignis: TGedcomFamilienEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean overload;
procedure SchreibeGedcomTrauzeugen(ADatei: TGedcomDatei;
  const AZeugen: AnsiString; AUtf8: Boolean) overload;
procedure SchreibeGedcomTrauzeugen(var ADatei: TextFile;
  const AZeugen: AnsiString; AUtf8: Boolean) overload;
function SchreibeGedcomPaarEreigniskopf(ADatei: TGedcomDatei;
  const APaar: TGedcomExportPaar; const AEreignis: TGedcomPaarEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean overload;
function SchreibeGedcomPaarEreigniskopf(var ADatei: TextFile;
  const APaar: TGedcomExportPaar; const AEreignis: TGedcomPaarEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean overload;
procedure SchreibeGedcomPaarEheStatus(ADatei: TGedcomDatei;
  const AVerbindung: AnsiString) overload;
procedure SchreibeGedcomPaarEheStatus(var ADatei: TextFile;
  const AVerbindung: AnsiString) overload;
procedure SchreibeGedcomPaarVerlobung(ADatei: TGedcomDatei;
  const AVerbindung: AnsiString) overload;
procedure SchreibeGedcomPaarVerlobung(var ADatei: TextFile;
  const AVerbindung: AnsiString) overload;
procedure SchreibeGedcomPaarEheNotiz(ADatei: TGedcomDatei;
  const APaar: TGedcomExportPaar) overload;
procedure SchreibeGedcomPaarEheNotiz(var ADatei: TextFile;
  const APaar: TGedcomExportPaar) overload;
procedure SchreibeGedcomEreignisOrt(ADatei: TGedcomDatei;
  const AName: AnsiString; const AOrt: TGedcomEreignisOrt; AUtf8: Boolean) overload;
procedure SchreibeGedcomEreignisOrt(var ADatei: TextFile;
  const AName: AnsiString; const AOrt: TGedcomEreignisOrt; AUtf8: Boolean) overload;
procedure SchreibeGedcomEreignisOrtVerweis(ADatei: TGedcomDatei;
  ANummer: Integer; var AOrtsliste: AnsiString) overload;
procedure SchreibeGedcomEreignisOrtVerweis(var ADatei: TextFile;
  ANummer: Integer; var AOrtsliste: AnsiString) overload;

implementation

uses SysUtils, StrUtils, LConvEncoding, AHNHelpers, AHNZeichenHelfer,
  AHNGedcomExportModell, AHNGedcomTags, AHNFamilienname;

const
  EheVerbindungVerlobung = 'Verlobung';

{ Im Port sind alle Zeichenketten UTF-8. Fuer die UTF-8-Ausgabe bleiben sie
  unveraendert; fuer die ANSI-Ausgabe werden sie nach CP1252 gewandelt. }
function GedcomText(const AText: AnsiString; AUtf8: Boolean): AnsiString;
begin
  if AUtf8 then
    Result := AText
  else
    Result := AnsiString(UTF8ToCP1252(string(AText)));
end;

const
  GedcomSchreibweise = 'Schrw.: ';
  GedcomLebt = 'lebt: ';
  GedcomQuelleVon = 'FROM ';
  GedcomQuelleBis = ' TO ';

procedure TGedcomDatei.Schreibe(ALevel: Integer; const ATag, AWert: AnsiString);
var
  Zeile: AnsiString;
begin
  Zeile := IntToStr(ALevel) + ' ' + ATag;
  if AWert <> '' then
    Zeile := Zeile + ' ' + AWert;
  SchreibeZeile(Zeile);
end;

procedure TGedcomDatei.Schreibe(ALevel: Integer; const ATag: AnsiString);
begin
  Schreibe(ALevel, ATag, '');
end;

procedure TGedcomDatei.SchreibeDatensatz(const AXref, ATag: AnsiString);
begin
  SchreibeZeile('0 ' + AXref + ' ' + ATag);
end;

procedure SchreibeGedcomFeld(ADatei: TGedcomDatei; ALevel: Integer;
  const ATag, AWert: AnsiString; AUtf8: Boolean);
var
  Text: AnsiString;
begin
  if Trim(AWert) = '' then Exit;
  Text := AWert;
  Text := GedcomText(Text, AUtf8);
  ADatei.Schreibe(ALevel, ATag, Text);
end;

{ Schreibt einen Text als GEDCOM-NOTE-Folge. Die erste Zeile erhaelt
  ALevel/ATag, Folgezeilen derselben Zeile werden mit CONC angehaengt.
  Die Laenge wird in Bytes begrenzt, damit auch UTF-8-Zeilen die
  GEDCOM-5.5.1-Grenze von 255 Zeichen nicht ueberschreiten und keine
  Mehrbyte-Sequenz zerschnitten wird. }
function SchreibeGedcomNotizText(ADatei: TGedcomDatei;
  ALevel: Integer; const ATag: AnsiString;
  AFortsetzungLevel: Integer; const AFortsetzungTag: AnsiString;
  const AText: AnsiString; AUtf8: Boolean): Integer;
const
  MaxBytes = 245;
var
  Text, Teil: AnsiString;
  StartPos, Ende, Laenge: Integer;
begin
  Result := 0;
  Text := AText;
  Text := GedcomText(Text, AUtf8);
  Laenge := Length(Text);
  if Laenge = 0 then
  begin
    ADatei.Schreibe(ALevel, ATag);
    Result := 1;
    Exit;
  end;
  StartPos := 1;
  while StartPos <= Laenge do
  begin
    Ende := StartPos + MaxBytes - 1;
    if Ende > Laenge then Ende := Laenge;
    if AUtf8 and (Ende < Laenge) then
      while (Ende > StartPos) and
        ((Ord(Text[Ende + 1]) and $C0) = $80) do
        Dec(Ende);
    Teil := Copy(Text, StartPos, Ende - StartPos + 1);
    if Result = 0 then
      ADatei.Schreibe(ALevel, ATag, Teil)
    else
      ADatei.Schreibe(AFortsetzungLevel, AFortsetzungTag, Teil);
    Inc(Result);
    StartPos := Ende + 1;
  end;
end;

function SchreibeGedcomPaarEreigniskopf(ADatei: TGedcomDatei;
  const APaar: TGedcomExportPaar; const AEreignis: TGedcomPaarEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean overload;
begin
  if AArt = gfeKirche then
    Result := (Trim(APaar.Verbindung) = 'E') or (Trim(APaar.Verbindung) = 'A')
  else
    Result := ((Trim(AEreignis.Datum) <> '') and
      (Trim(AEreignis.Datum) <> '.  .')) or (Trim(AEreignis.Ort) <> '');
  if not Result then Exit;
  if AArt = gfeScheidung then
    ADatei.Schreibe(1, GedTagDIV)
  else
  begin
    ADatei.Schreibe(1, GedTagMARR);
    if (AArt = gfeKirche) and (Trim(APaar.Verbindung) = 'E') and
       (((Trim(AEreignis.Datum) <> '') and
         (Trim(AEreignis.Datum) <> '.  .')) or
        (Trim(AEreignis.Ort) <> '')) then
      ADatei.Schreibe(2, GedTagTYPE, 'RELI')
    else if (AArt = gfeStandesamt) and
      ((Trim(AEreignis.Datum) <> '') or (Trim(AEreignis.Ort) <> '')) then
      ADatei.Schreibe(2, GedTagTYPE, 'CIVIL');
  end;
  if Trim(AEreignis.Datum) <> '' then
    ADatei.Schreibe(2, GedTagDATE, AEreignis.Datum);
end;

procedure SchreibeGedcomPaarEheStatus(ADatei: TGedcomDatei;
  const AVerbindung: AnsiString) overload;
begin
  if Pos('E', AVerbindung) > 0 then
    ADatei.Schreibe(1, GedTagExtSTAT, 'MARRIED');
  if Pos('A', AVerbindung) > 0 then
    ADatei.Schreibe(1, GedTagExtSTAT, 'NOT MARRIED');
end;

procedure SchreibeGedcomPaarVerlobung(ADatei: TGedcomDatei;
  const AVerbindung: AnsiString) overload;
begin
  if Trim(AVerbindung) = GedcomPaarVerlobung then
    ADatei.Schreibe(1, GedTagENGA);
end;

procedure SchreibeGedcomPaarEheNotiz(ADatei: TGedcomDatei;
  const APaar: TGedcomExportPaar) overload;
begin
  if (APaar.Verbindung = 'A') and (Trim(APaar.Vater) <> '') and
     (Trim(APaar.Mutter) <> '') then
    ADatei.Schreibe(1, GedTagNOTE, 'not marr');
end;

procedure SchreibeGedcomEheStatus(ADatei: TGedcomDatei;
  const AVerbindung: AnsiString) overload;
begin
  if SameText(Trim(AVerbindung), EheVerbindungVerlobung) then
    ADatei.Schreibe(1, GedTagENGA);
  if Pos('Ehes', AVerbindung) > 0 then
    ADatei.Schreibe(1, GedTagExtSTAT, 'MARRIED');
  if Pos('and', AVerbindung) > 0 then
    ADatei.Schreibe(1, GedTagExtSTAT, 'NOT MARRIED');
end;

procedure SchreibeGedcomVorfahrenEheNotiz(ADatei: TGedcomDatei;
  const AVerbindung, AEintrag: AnsiString) overload;
begin
  if (Pos('and', AVerbindung) > 0) and
     (Trim(Copy(AEintrag, 1, 6)) <> '') and
     (Trim(Copy(AEintrag, 7, 6)) <> '') then
    ADatei.Schreibe(1, GedTagNOTE, 'not marr');
end;

function SchreibeGedcomVorfahrenFamilienEreignis(ADatei: TGedcomDatei;
  const AEreignis: TGedcomFamilienEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean overload;
begin
  Result := (Trim(AEreignis.Jahr) > '..') or (Trim(AEreignis.Ort) <> '');
  if not Result then Exit;
  if AArt = gfeScheidung then
    ADatei.Schreibe(1, GedTagDIV)
  else
  begin
    ADatei.Schreibe(1, GedTagMARR);
    if AArt = gfeKirche then ADatei.Schreibe(2, GedTagTYPE, 'RELI')
    else ADatei.Schreibe(2, GedTagTYPE, 'CIVIL');
  end;
  if Trim(AEreignis.Jahr) <> '' then
    ADatei.Schreibe(2, GedTagDATE,
      GedcomDatum(AEreignis.Tag, AEreignis.Monat, AEreignis.Jahr));
end;

procedure SchreibeGedcomTrauzeugen(ADatei: TGedcomDatei;
  const AZeugen: AnsiString; AUtf8: Boolean) overload;
begin
  SchreibeGedcomFeld(ADatei, 2, GedTagExtWITN, AZeugen, AUtf8);
end;

procedure SchreibeGedcomQuellenverweis(ADatei: TGedcomDatei;
  ASatznummer: Integer; APerson: Boolean) overload;
begin
  if APerson then
    ADatei.Schreibe(1, GedTagSOUR, '@S' + IntToStr(ASatznummer) + '@')
  else
    ADatei.Schreibe(2, GedTagSOUR, '@S' + IntToStr(ASatznummer) + '@');
end;

procedure SchreibeGedcomTaufpaten(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; AUtf8: Boolean) overload;
begin
  SchreibeGedcomFeld(ADatei, 2, GedTagExtGODP, APerson.Taufpaten, AUtf8);
end;

procedure SchreibeGedcomTodesursache(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; AUtf8: Boolean) overload;
begin
  SchreibeGedcomFeld(ADatei, 2, GedTagCAUS, APerson.Todesursache, AUtf8);
end;

procedure SchreibeGedcomEreignisOrt(ADatei: TGedcomDatei;
  const AName: AnsiString; const AOrt: TGedcomEreignisOrt; AUtf8: Boolean) overload;
var
  Text: AnsiString;
begin
  { Ein Komma im Ortsnamen wuerde in PLAC als Hierarchietrenner gelesen.
    Deshalb bleibt der Name dann als Ganzes stehen; die Verwaltungsdaten
    folgen im zugehoerigen _LOC-Datensatz. }
  if Pos(',', AName) > 0 then
    Text := AName
  else
    Text := AName + ',' + AOrt.Kreis + ',' + AOrt.Bundesland + ',' + AOrt.Land;
  Text := GedcomText(Text, AUtf8);
  ADatei.Schreibe(2, GedTagPLAC, Text);
end;

procedure SchreibeGedcomEreignisOrtVerweis(ADatei: TGedcomDatei;
  ANummer: Integer; var AOrtsliste: AnsiString) overload;
var
  Nummer: AnsiString;
begin
  ADatei.Schreibe(3, GedTagExtLOC, '@P' + IntToStr(ANummer) + '@');
  Nummer := Zahl6(ANummer);
  if Pos(Nummer, AOrtsliste) = 0 then
    AOrtsliste := AOrtsliste + Nummer + '*';
end;

function SchreibeGedcomPersonEreigniskopf(ADatei: TGedcomDatei;
  const AEreignis: TGedcomPersonEreignis;
  AErzwingen: Boolean): Boolean overload;
begin
  Result := AErzwingen or (Trim(AEreignis.Jahr) <> '') or
    (Trim(AEreignis.Ort) <> '');
  if not Result then Exit;
  case AEreignis.Art of
    gpeGeburt: ADatei.Schreibe(1, GedTagBIRT);
    gpeTaufe: ADatei.Schreibe(1, GedTagCHR);
    gpeTod: ADatei.Schreibe(1, GedTagDEAT);
    gpeBestattung: ADatei.Schreibe(1, GedTagBURI);
  end;
  if Trim(AEreignis.Jahr) <> '' then
    ADatei.Schreibe(2, GedTagDATE,
      GedcomDatum(AEreignis.Tag, AEreignis.Monat, AEreignis.Jahr));
end;

constructor TGedcomStreamDatei.CreateDatei(const ADateiname: string;
  AKapazitaet: Integer);
begin
  inherited Create;
  if AKapazitaet < 4096 then
    AKapazitaet := 4096;
  FBufSize := AKapazitaet;
  SetLength(FBuffer, FBufSize);
  FBufLen := 0;
  FStream := TFileStream.Create(ADateiname, fmCreate);
end;

destructor TGedcomStreamDatei.Destroy;
begin
  Schliesse;
  inherited Destroy;
end;

procedure TGedcomStreamDatei.Flush;
begin
  if FBufLen = 0 then Exit;
  if FStream = nil then
    raise Exception.Create('GEDCOM-Ausgabestrom ist nicht geoeffnet.');
  FStream.WriteBuffer(FBuffer[1], FBufLen);
  FBufLen := 0;
end;

procedure TGedcomStreamDatei.Schliesse;
begin
  Flush;
  if FStream <> nil then
  begin
    FStream.Free;
    FStream := nil;
  end;
end;

procedure TGedcomStreamDatei.SchreibeZeile(const AText: AnsiString);
var
  Len: Integer;
begin
  if FStream = nil then
    raise Exception.Create('GEDCOM-Ausgabestrom ist nicht geoeffnet.');
  Len := Length(AText);
  if Len > 0 then
  begin
    if Len >= FBufSize then
    begin
      Flush;
      FStream.WriteBuffer(AText[1], Len);
    end
    else
    begin
      if FBufLen + Len > FBufSize then
        Flush;
      Move(AText[1], FBuffer[FBufLen + 1], Len);
      Inc(FBufLen, Len);
    end;
  end;
  if FBufLen + 2 > FBufSize then
    Flush;
  FBuffer[FBufLen + 1] := #13;
  FBuffer[FBufLen + 2] := #10;
  Inc(FBufLen, 2);
end;

constructor TGedcomTextDatei.Create(var ADatei: TextFile);
begin
  inherited Create;
  FDatei := @ADatei;
end;

procedure TGedcomTextDatei.SchreibeZeile(const AText: AnsiString);
begin
  WriteLn(FDatei^, AText);
end;

constructor TGedcomFamilienverweisSchreiber.Create(var ADatei: TextFile);
begin
  inherited Create;
  FDatei := TGedcomTextDatei.Create(ADatei);
  FOwnsDatei := True;
end;

constructor TGedcomFamilienverweisSchreiber.Create(ADatei: TGedcomDatei);
begin
  inherited Create;
  FDatei := ADatei;
  FOwnsDatei := False;
end;

destructor TGedcomFamilienverweisSchreiber.Destroy;
begin
  if FOwnsDatei then
    FDatei.Free;
  inherited Destroy;
end;

procedure TGedcomFamilienverweisSchreiber.Schreibe(AKind: Boolean;
  const ANummer: AnsiString);
begin
  if AKind then
    FDatei.Schreibe(1, GedTagFAMC, '@F' + IntToStr(StrToInt(ANummer)) + '@')
  else
    FDatei.Schreibe(1, GedTagFAMS, '@F' + IntToStr(StrToInt(ANummer)) + '@');
end;

procedure SchreibeGedcomVorfahrenFamilienkopf(ADatei: TGedcomDatei;
  const AEintrag: AnsiString) overload;
var
  Vater, Mutter, Kinder: AnsiString;
  I, Anzahl: Integer;
begin
  ADatei.SchreibeDatensatz('@F' + IntToStr(StrToInt(RightStr(AEintrag, 6))) + '@',
    GedTagFAM);
  Vater := Copy(AEintrag, 1, 6);
  if Vater <> '000000' then
    ADatei.Schreibe(1, GedTagHUSB, '@I' + IntToStr(StrToInt(Vater)) + '@');
  Mutter := Copy(AEintrag, 7, 6);
  if Mutter <> '000000' then
    ADatei.Schreibe(1, GedTagWIFE, '@I' + IntToStr(StrToInt(Mutter)) + '@');
  if Length(AEintrag) > 18 then
  begin
    Kinder := Copy(AEintrag, 13, Length(AEintrag) - 18);
    Anzahl := Round(Length(Kinder) / 7);
    for I := 1 to Anzahl do
      ADatei.Schreibe(1, GedTagCHIL, '@I' +
        IntToStr(StrToInt(Copy(AEintrag, 7 * (I - 1) + 14, 6))) + '@');
  end;
end;

procedure SchreibeGedcomPaarFamilienkopf(ADatei: TGedcomDatei;
  const APaar: TGedcomExportPaar) overload;
var
  I: Integer;
begin
  ADatei.SchreibeDatensatz('@F' + APaar.Nummer + '@', GedTagFAM);
  if APaar.Vater <> '000000' then
    ADatei.Schreibe(1, GedTagHUSB, '@I' + IntToStr(StrToInt(APaar.Vater)) + '@');
  if APaar.Mutter <> '000000' then
    ADatei.Schreibe(1, GedTagWIFE, '@I' + IntToStr(StrToInt(APaar.Mutter)) + '@');
  if Length(APaar.Kinder) > 0 then
    for I := 1 to Round(Length(APaar.Kinder) / 7) do
      ADatei.Schreibe(1, GedTagCHIL, '@I' +
        IntToStr(StrToInt(Copy(APaar.Kinder, 7 * (I - 1) + 1, 6))) + '@');
end;

procedure SchreibeGedcomVorfahrenFamilienverweise(ADatei: TGedcomDatei;
  APaare, AKinder: TStrings; ALaufnummer: Integer) overload;
var
  I: Integer;
  Nummer, Eintrag: AnsiString;
begin
  Nummer := Zahl6(ALaufnummer);
  for I := 0 to APaare.Count - 1 do
  begin
    Eintrag := APaare[I];
    if (Copy(Eintrag, 1, 6) = Nummer) or
       (Copy(Eintrag, 7, 6) = Nummer) then
      ADatei.Schreibe(1, GedTagFAMS,
        '@F' + IntToStr(StrToInt(RightStr(Eintrag, 6))) + '@');
  end;
  for I := 0 to AKinder.Count - 1 do
  begin
    Eintrag := AKinder[I];
    if Pos('*' + Nummer, Eintrag) > 0 then
      ADatei.Schreibe(1, GedTagFAMC,
        '@F' + IntToStr(StrToInt(RightStr(Eintrag, 6))) + '@');
  end;
end;

procedure SchreibeGedcomWohnsitz(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean) overload;
var
  HatWohnsitz: Boolean;
  Text: AnsiString;

  procedure SchreibeFeld(ALevel: Integer; const ATag, AWert: AnsiString);
  begin
    if Trim(AWert) = '' then Exit;
    if AVorfahren then Text := AWert else Text := Trim(AWert);
    Text := GedcomText(Text, AUtf8);
    ADatei.Schreibe(ALevel, ATag, Text);
  end;

begin
  HatWohnsitz := (Trim(APerson.Lebensort) <> '') or
    (Trim(APerson.Adresse1) <> '') or (Trim(APerson.Adresse2) <> '') or
    (Trim(APerson.Adresszusatz) <> '') or (Trim(APerson.PLZ) <> '') or
    (Trim(APerson.Ort) <> '') or (Trim(APerson.Telefon) <> '') or
    (Trim(APerson.Email) <> '') or (Trim(APerson.Webseite) <> '');
  if not HatWohnsitz then Exit;
  ADatei.Schreibe(1, GedTagRESI);
  SchreibeFeld(2, GedTagPLAC, APerson.Lebensort);
  if Trim(APerson.Adresse1) <> '' then
  begin
    ADatei.Schreibe(2, GedTagADDR);
    SchreibeFeld(3, GedTagADR1, APerson.Adresse1);
  end;
  SchreibeFeld(3, GedTagADR2, APerson.Adresse2);
  SchreibeFeld(3, GedTagADR3, APerson.Adresszusatz);
  SchreibeFeld(3, GedTagPOST, APerson.PLZ);
  SchreibeFeld(3, GedTagCITY, APerson.Ort);
  SchreibeFeld(2, GedTagPHON, APerson.Telefon);
  SchreibeFeld(2, GedTagEMAIL, APerson.Email);
  SchreibeFeld(2, GedTagWWW, APerson.Webseite);
end;

procedure SchreibeGedcomOrt(ADatei: TGedcomDatei; ANummer: Integer;
  const AOrt: TGedcomExportOrt; AUtf8, AVorfahren: Boolean) overload;
begin
  ADatei.SchreibeDatensatz('@P' + IntToStr(ANummer) + '@', GedTagExtLOC);
  SchreibeGedcomFeld(ADatei, 1, GedTagNAME, AOrt.Name, AUtf8);
  SchreibeGedcomFeld(ADatei, 1, GedTagExtABBR, AOrt.Abkuerzung, AUtf8);
  SchreibeGedcomFeld(ADatei, 1, GedTagExtFPOST, AOrt.PLZ, False);
  SchreibeGedcomFeld(ADatei, 1, GedTagExtFCNTY, AOrt.Kreis, AUtf8);
  SchreibeGedcomFeld(ADatei, 1, GedTagExtFSTAE, AOrt.Bundesland, AUtf8);
  SchreibeGedcomFeld(ADatei, 1, GedTagExtFCTRY, AOrt.Land, AUtf8);
  SchreibeGedcomFeld(ADatei, 1, GedTagExtGOV, AOrt.GOV, AUtf8);
  if AVorfahren then
  begin
    SchreibeGedcomFeld(ADatei, 1, GedTagExtMAIDENHEAD, AOrt.Maidenhead, False);
  end
  else
  begin
    if (Trim(AOrt.Breite) <> '') or (Trim(AOrt.Laenge) <> '') then
      ADatei.Schreibe(1, GedTagMAP);
    SchreibeGedcomFeld(ADatei, 2, GedTagLONG, AOrt.Laenge, AUtf8);
    SchreibeGedcomFeld(ADatei, 2, GedTagLATI, AOrt.Breite, AUtf8);
    SchreibeGedcomFeld(ADatei, 1, GedTagExtMAIDENHEAD, AOrt.Maidenhead, False);
  end;
end;

procedure SchreibeGedcomQuelle(ADatei: TGedcomDatei;
  const AQuelle: TGedcomExportQuelle;
  AUtf8, AVorfahren: Boolean) overload;
var
  Zeitraum, Nummer: AnsiString;
  HatDaten, HatRepo: Boolean;
begin
  if AVorfahren then
    Nummer := IntToStr(AQuelle.Nummer)
  else
    Nummer := IntToStr(AQuelle.Satznummer);
  ADatei.SchreibeDatensatz('@S' + Nummer + '@', GedTagSOUR);
  SchreibeGedcomFeld(ADatei, 1, GedTagTITL, AQuelle.Titel, AUtf8);
  SchreibeGedcomFeld(ADatei, 1, GedTagABBR, AQuelle.Abkuerzung, AUtf8);
  Zeitraum := '';
  if Trim(AQuelle.Von) <> '' then
    Zeitraum := GedcomQuelleVon + AQuelle.Von;
  if Trim(AQuelle.Bis) <> '' then
  begin
    if AVorfahren then Zeitraum := Trim(Zeitraum);
    Zeitraum := Zeitraum + GedcomQuelleBis + AQuelle.Bis;
  end;
  HatDaten := (Trim(AQuelle.Ereignis) <> '') or (Trim(Zeitraum) <> '') or
    (Trim(AQuelle.Standort) <> '');
  if HatDaten then
  begin
    ADatei.Schreibe(1, GedTagDATA);
    if Trim(AQuelle.Ereignis) <> '' then
      SchreibeGedcomFeld(ADatei, 2, GedTagEVEN, AQuelle.Ereignis, AUtf8)
    else
      ADatei.Schreibe(2, GedTagEVEN);
    SchreibeGedcomFeld(ADatei, 3, GedTagDATE, Zeitraum, AUtf8);
    SchreibeGedcomFeld(ADatei, 3, GedTagPLAC, AQuelle.Standort, AUtf8);
  end;
  SchreibeGedcomFeld(ADatei, 1, GedTagPUBL, AQuelle.Publikation, AUtf8);
  SchreibeGedcomQuellenBemerkung(ADatei, AQuelle.Bemerkung, AUtf8);
  HatRepo := (Trim(AQuelle.Bestand) <> '') or (Trim(AQuelle.Medium) <> '');
  if HatRepo then
  begin
    ADatei.Schreibe(1, GedTagREPO, '@R' + Nummer + '@');
    if Trim(AQuelle.Bestand) <> '' then
      SchreibeGedcomFeld(ADatei, 2, GedTagCALN, AQuelle.Bestand, AUtf8)
    else
      ADatei.Schreibe(2, GedTagCALN);
    SchreibeGedcomFeld(ADatei, 3, GedTagMEDI, AQuelle.Medium, AUtf8);
    ADatei.SchreibeDatensatz('@R' + Nummer + '@', GedTagREPO);
    SchreibeGedcomFeld(ADatei, 1, GedTagNAME, AQuelle.Standort, AUtf8);
  end;
end;

procedure SchreibeGedcomQuellenBemerkung(ADatei: TGedcomDatei;
  const AText: AnsiString; AUtf8: Boolean) overload;
begin
  if Trim(AText) = '' then Exit;
  SchreibeGedcomNotizText(ADatei, 1, GedTagNOTE, 2, GedTagCONC,
    AText, AUtf8);
end;

procedure SchreibeGedcomKommentar(ADatei: TGedcomDatei; AZeilen: TStrings;
  var ANotizMerker, AIndex: Integer; AUtf8, AVorfahren: Boolean) overload;
begin
  if AZeilen.Count = 0 then Exit;
  if ANotizMerker = 0 then
  begin
    if not AVorfahren then ANotizMerker := 1;
    SchreibeGedcomNotizText(ADatei, 1, GedTagNOTE, 2, GedTagCONC,
      AZeilen[0], AUtf8);
  end
  else
    SchreibeGedcomNotizText(ADatei, 2, GedTagCONT, 2, GedTagCONC,
      AZeilen[0], AUtf8);
  if not AVorfahren then ANotizMerker := 1;
  if AVorfahren then AIndex := 1;
  while AIndex < AZeilen.Count do
  begin
    if not AVorfahren then ANotizMerker := 1;
    SchreibeGedcomNotizText(ADatei, 2, GedTagCONT, 2, GedTagCONC,
      AZeilen[AIndex], AUtf8);
    Inc(AIndex);
  end;
end;

procedure SchreibeGedcomPersonZusatzNotizen(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; var ANotizMerker: Integer;
  AUtf8, AVorfahren: Boolean) overload;
var
  Teile: TNamexTeile;
begin
  { Der aktuelle Referenzstand schreibt die Notizen fuer beide Varianten
    gleich; AVorfahren bleibt Teil der Schnittstelle der Altaufrufer. }
  if AVorfahren then ;
  ZerlegeNamex(APerson.Namex, Teile);
  if Trim(Teile.Alias) <> '' then
  begin
    if ANotizMerker = 0 then
    begin
      ANotizMerker := 1;
      SchreibeGedcomNotizText(ADatei, 1, GedTagNOTE, 2, GedTagCONC,
        GedcomSchreibweise + Teile.Alias, AUtf8);
    end
    else
      SchreibeGedcomNotizText(ADatei, 2, GedTagCONT, 2, GedTagCONC,
        GedcomSchreibweise + Teile.Alias, AUtf8);
    ANotizMerker := 1;
  end;
  if Trim(APerson.Lebt) = 'j' then
  begin
    if ANotizMerker = 0 then
    begin
      ANotizMerker := 1;
      SchreibeGedcomNotizText(ADatei, 1, GedTagNOTE, 2, GedTagCONC,
        GedcomLebt + APerson.Lebt, AUtf8);
    end
    else
      SchreibeGedcomNotizText(ADatei, 2, GedTagCONT, 2, GedTagCONC,
        GedcomLebt + APerson.Lebt, AUtf8);
    ANotizMerker := 1;
  end;
end;

procedure SchreibeGedcomPersonKennung(ADatei: TGedcomDatei; ANummer: Integer) overload;
begin
  ADatei.SchreibeDatensatz('@I' + IntToStr(ANummer) + '@', GedTagINDI);
end;

procedure SchreibeGedcomPersonFelder(ADatei: TGedcomDatei;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean) overload;
var
  Vorname, Text, Geschlecht: AnsiString;
  Teile: TNamexTeile;
  Familiennamen: TStringList;
  I: Integer;
begin
  Vorname := GedcomExportVornamen(APerson.Vornamen, AVorfahren);
  Text := Vorname + ' /' + GedcomExportName(Trim(APerson.Name)) + '/';
  Text := GedcomText(Text, AUtf8);
  ADatei.Schreibe(1, GedTagNAME, Text);
  ZerlegeNamex(APerson.Namex, Teile);
  { GEDCOM-L: _RUFNAME ist unmittelbar dem primaeren NAME untergeordnet
    und muss UTF-8-kodiert werden wie die uebrigen Namensteile. }
  Text := GedcomVornamenNormalisieren(Trim(APerson.Rufname));
  if Text <> '' then
  begin
    Text := GedcomText(Text, AUtf8);
    ADatei.Schreibe(2, GedTagExtRUFNAME, Text);
  end;
  if Trim(Teile.Alias) <> '' then
  begin
    Text := GedcomExportName(Teile.Alias);
    Text := GedcomText(Text, AUtf8);
    ADatei.Schreibe(1, GedTagNAME, '/' + Text + '/');
    ADatei.Schreibe(2, GedTagTYPE, 'aka');
  end;
  if Trim(Teile.Familienname) <> '' then
  begin
    Familiennamen := TStringList.Create;
    try
      ExtractStrings([','], [], PChar(Teile.Familienname), Familiennamen);
      for I := 0 to Familiennamen.Count - 1 do
      begin
        Text := Trim(Familiennamen[I]);
        if Text = '' then Continue;
        Text := Vorname + ' /' + GedcomExportName(Text) + '/';
        Text := GedcomText(Text, AUtf8);
        ADatei.Schreibe(1, GedTagNAME, Text);
        ADatei.Schreibe(2, GedTagTYPE, 'married');
      end;
    finally
      Familiennamen.Free;
    end;
  end;
  if Trim(APerson.Hausname) <> '' then
  begin
    { Hof-/Hausname ist ein Besitzattribut (PROP) und kein Name. }
    Text := APerson.Hausname;
    Text := GedcomText(Text, AUtf8);
    ADatei.Schreibe(1, GedTagPROP, Text);
  end;
  if AVorfahren then
    Geschlecht := UpperCase(APerson.Geschlecht)
  else
    Geschlecht := UCaseOSB(APerson.Geschlecht);
  if Geschlecht = 'W' then
    ADatei.Schreibe(1, GedTagSEX, 'F')
  else if Geschlecht = 'M' then
    ADatei.Schreibe(1, GedTagSEX, 'M')
  else if (Geschlecht = 'X') or (Trim(APerson.Geschlecht) = '') then
    ADatei.Schreibe(1, GedTagSEX, 'U');
  SchreibeGedcomFeld(ADatei, 1, GedTagOCCU, APerson.Beruf, AUtf8);
  SchreibeGedcomFeld(ADatei, 1, GedTagRELI, APerson.Religion, AUtf8);
  SchreibeGedcomFeld(ADatei, 1, GedTagIDNO, APerson.ID, False);
end;

procedure SchreibeGedcomKopf(ADatei: TGedcomDatei; const ADateiname: AnsiString;
  AAnsi, AUtf8, AUnicode: Boolean; var AAnsiFlag, AUtf8Flag, AWeiteresFlag: Integer) overload;
var
  St4, St5, Tag, Monat, Jahr: AnsiString;
begin
  if AUtf8 then
    ADatei.SchreibeZeile(#$EF#$BB#$BF + '0 ' + GedTagHEAD)
  else
    ADatei.Schreibe(0, GedTagHEAD);
  AAnsiFlag := 0;
  AUtf8Flag := 0;
  AWeiteresFlag := 0;
  if AAnsi then
  begin
    AAnsiFlag := 1;
    ADatei.Schreibe(1, GedTagCHAR, 'ANSI');
  end
  else if AUtf8 then
  begin
    AUtf8Flag := 1;
    ADatei.Schreibe(1, GedTagCHAR, 'UTF-8');
  end
  else if AUnicode then
  begin
    AUtf8Flag := 1;
    ADatei.Schreibe(1, GedTagCHAR, 'Unicode');
  end;
  ADatei.Schreibe(1, GedTagSOUR, 'AHNENWIN');
  ADatei.Schreibe(2, GedTagVERS, '5.1');
  ADatei.Schreibe(1, GedTagDEST, 'OTHER');
  St4 := DateToStr(Date);
  Jahr := Copy(St4, 7, 4);
  St5 := DateToStr(Date);
  Monat := Copy(St5, 4, 2);
  St4 := DateToStr(Date);
  Tag := Copy(St4, 1, 2);
  ADatei.Schreibe(1, GedTagDATE, GedcomDatum(Tag, Monat, Jahr));
  if AUtf8Flag = 1 then
    ADatei.Schreibe(1, GedTagFILE, GedcomText(ExtractFileName(ADateiname), True))
  else
    ADatei.Schreibe(1, GedTagFILE, ExtractFileName(ADateiname));
  ADatei.Schreibe(1, GedTagSUBM, '@S0@');
  ADatei.Schreibe(1, GedTagGEDC);
  ADatei.Schreibe(2, GedTagVERS, '5.5.1');
  ADatei.Schreibe(2, GedTagFORM, 'LINEAGE-LINKED');
  ADatei.Schreibe(1, GedTagPLAC);
  ADatei.Schreibe(2, GedTagFORM, 'place, county, state, country');
end;

procedure SchreibeGedcomAbsender(ADatei: TGedcomDatei;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean) overload;
var
  Name: AnsiString;
begin
  ADatei.Schreibe(1, GedTagLANG, 'German');
  ADatei.SchreibeDatensatz('@S0@', GedTagSUBM);
  if Trim(AAbsender.Name) = '' then
    ADatei.Schreibe(1, GedTagNAME, 'UNKNOWN')
  else
  begin
    Name := Trim(AAbsender.Name);
    if Trim(AAbsender.Vorname) <> '' then
      Name := Name + ' ' + Trim(AAbsender.Vorname);
    SchreibeGedcomFeld(ADatei, 1, GedTagNAME, Name, AUtf8);
    SchreibeGedcomFeld(ADatei, 1, GedTagADDR, Name, AUtf8);
    SchreibeGedcomFeld(ADatei, 2, GedTagADR1, AAbsender.Name, AUtf8);
    SchreibeGedcomFeld(ADatei, 2, GedTagADR2, AAbsender.Vorname, AUtf8);
    SchreibeGedcomFeld(ADatei, 2, GedTagPOST, AAbsender.PLZ, AUtf8);
    SchreibeGedcomFeld(ADatei, 2, GedTagCITY, AAbsender.Ort, AUtf8);
    SchreibeGedcomFeld(ADatei, 1, GedTagPHON, AAbsender.Telefon, AUtf8);
    SchreibeGedcomFeld(ADatei, 1, GedTagEMAIL, AAbsender.Email, AUtf8);
  end;
end;


procedure SchreibeGedcomAbsender(var ADatei: TextFile;
  const AAbsender: TGedcomAbsender; AUtf8: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomAbsender(TextDatei, AAbsender, AUtf8);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomKopf(var ADatei: TextFile; const ADateiname: AnsiString;
  AAnsi, AUtf8, AUnicode: Boolean; var AAnsiFlag, AUtf8Flag, AWeiteresFlag: Integer) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomKopf(TextDatei, ADateiname, AAnsi, AUtf8, AUnicode, AAnsiFlag, AUtf8Flag, AWeiteresFlag);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomPersonKennung(var ADatei: TextFile; ANummer: Integer) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomPersonKennung(TextDatei, ANummer);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomPersonFelder(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomPersonFelder(TextDatei, APerson, AUtf8, AVorfahren);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomPersonZusatzNotizen(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; var ANotizMerker: Integer;
  AUtf8, AVorfahren: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomPersonZusatzNotizen(TextDatei, APerson, ANotizMerker, AUtf8, AVorfahren);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomKommentar(var ADatei: TextFile; AZeilen: TStrings;
  var ANotizMerker, AIndex: Integer; AUtf8, AVorfahren: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomKommentar(TextDatei, AZeilen, ANotizMerker, AIndex, AUtf8, AVorfahren);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomQuellenBemerkung(var ADatei: TextFile;
  const AText: AnsiString; AUtf8: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomQuellenBemerkung(TextDatei, AText, AUtf8);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomQuelle(var ADatei: TextFile;
  const AQuelle: TGedcomExportQuelle;
  AUtf8, AVorfahren: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomQuelle(TextDatei, AQuelle, AUtf8, AVorfahren);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomOrt(var ADatei: TextFile; ANummer: Integer;
  const AOrt: TGedcomExportOrt; AUtf8, AVorfahren: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomOrt(TextDatei, ANummer, AOrt, AUtf8, AVorfahren);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomWohnsitz(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8, AVorfahren: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomWohnsitz(TextDatei, APerson, AUtf8, AVorfahren);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomVorfahrenFamilienverweise(var ADatei: TextFile;
  APaare, AKinder: TStrings; ALaufnummer: Integer) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomVorfahrenFamilienverweise(TextDatei, APaare, AKinder, ALaufnummer);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomVorfahrenFamilienkopf(var ADatei: TextFile;
  const AEintrag: AnsiString) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomVorfahrenFamilienkopf(TextDatei, AEintrag);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomPaarFamilienkopf(var ADatei: TextFile;
  const APaar: TGedcomExportPaar) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomPaarFamilienkopf(TextDatei, APaar);
  finally
    TextDatei.Free;
  end;
end;

function SchreibeGedcomPersonEreigniskopf(var ADatei: TextFile;
  const AEreignis: TGedcomPersonEreignis;
  AErzwingen: Boolean): Boolean overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  Result := SchreibeGedcomPersonEreigniskopf(TextDatei, AEreignis, AErzwingen);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomTaufpaten(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomTaufpaten(TextDatei, APerson, AUtf8);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomTodesursache(var ADatei: TextFile;
  const APerson: TGedcomExportPerson; AUtf8: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomTodesursache(TextDatei, APerson, AUtf8);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomQuellenverweis(var ADatei: TextFile;
  ASatznummer: Integer; APerson: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomQuellenverweis(TextDatei, ASatznummer, APerson);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomEheStatus(var ADatei: TextFile;
  const AVerbindung: AnsiString) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomEheStatus(TextDatei, AVerbindung);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomVorfahrenEheNotiz(var ADatei: TextFile;
  const AVerbindung, AEintrag: AnsiString) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomVorfahrenEheNotiz(TextDatei, AVerbindung, AEintrag);
  finally
    TextDatei.Free;
  end;
end;

function SchreibeGedcomVorfahrenFamilienEreignis(var ADatei: TextFile;
  const AEreignis: TGedcomFamilienEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  Result := SchreibeGedcomVorfahrenFamilienEreignis(TextDatei, AEreignis, AArt);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomTrauzeugen(var ADatei: TextFile;
  const AZeugen: AnsiString; AUtf8: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomTrauzeugen(TextDatei, AZeugen, AUtf8);
  finally
    TextDatei.Free;
  end;
end;

function SchreibeGedcomPaarEreigniskopf(var ADatei: TextFile;
  const APaar: TGedcomExportPaar; const AEreignis: TGedcomPaarEreignis;
  AArt: TGedcomFamilienEreignisArt): Boolean overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  Result := SchreibeGedcomPaarEreigniskopf(TextDatei, APaar, AEreignis, AArt);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomPaarEheStatus(var ADatei: TextFile;
  const AVerbindung: AnsiString) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomPaarEheStatus(TextDatei, AVerbindung);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomPaarVerlobung(var ADatei: TextFile;
  const AVerbindung: AnsiString) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomPaarVerlobung(TextDatei, AVerbindung);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomPaarEheNotiz(var ADatei: TextFile;
  const APaar: TGedcomExportPaar) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomPaarEheNotiz(TextDatei, APaar);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomEreignisOrt(var ADatei: TextFile;
  const AName: AnsiString; const AOrt: TGedcomEreignisOrt; AUtf8: Boolean) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomEreignisOrt(TextDatei, AName, AOrt, AUtf8);
  finally
    TextDatei.Free;
  end;
end;

procedure SchreibeGedcomEreignisOrtVerweis(var ADatei: TextFile;
  ANummer: Integer; var AOrtsliste: AnsiString) overload;
var
  TextDatei: TGedcomTextDatei;
begin
  TextDatei := TGedcomTextDatei.Create(ADatei);
  try
  SchreibeGedcomEreignisOrtVerweis(TextDatei, ANummer, AOrtsliste);
  finally
    TextDatei.Free;
  end;
end;

end.
