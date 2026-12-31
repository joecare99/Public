unit AHNHelpers;

{-------------------------------------------------------------------------------
  AHNHelpers - oeffentliche, reine Helfer der Rekonstruktion.

  Die urspruenglichen Implementierungen stammen aus lokalen Helfern der
  Originale (Adressen in den Kommentaren). Es gibt bewusst TWO
  Datums-Normalisierer: der von Unit1 (005D31EC) und der von Unit19
  (00550DA0) unterscheiden sich in der Prefix- und Laengen-Pruefung.
  Das Zusammenfuehren wuerde das Verhalten aendern.

  Diese Unit bildet zusammen mit AHNGlobals die Model-/Service-Schicht
  fuer die ViewModels (siehe docs\Architecture.md).
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StrUtils, DateUtils;

{ 005D3148 / 00550AB8: Zahl auf sechs Stellen mit fuehrenden Nullen. }
function Zahl6(n: Integer): AnsiString;
function ZahlRechts6(n: Integer): AnsiString;
function jahrFilterText(jahr: Integer): AnsiString;

procedure RoemischeZahl(ANummer: Integer; var AErgebnis: AnsiString);

{ 005D39D8: Zahl auf 25 Stellen mit fuehrenden Leerzeichen; laengere
  Strings werden von links abgeschnitten. }
function Zahl25(wert: Extended): string;

{ 00582C24: deutsches Datum in ein GEDCOM-Datum umwandeln. }
function GedcomDatum(const ATag, AMonat, AJahr: AnsiString): AnsiString;

{ Kommagetrennte Vornamen fuer Ahnenwin in Leerzeichen trennen. Auch ein
  Schraegstrich gilt als Trenner (GEDCOM reserviert "/" fuer den Nachnamen).
  Ohne Komma und Schraegstrich bleibt der Wert unveraendert; leere Teile
  werden verworfen und die verbleibenden Teile getrimmt. }
function GedcomVornamenNormalisieren(const AWert: string): string;

{ False: nicht abbildbar; AOriginalSichern: Original im Kommentar aufbewahren. }
function GedcomDatumAufteilen(const AWert: string; out ATag, AMonat,
  AJahr: string; out AOriginalSichern: Boolean): Boolean;

{ Position eines Kalendertages in den vier-Monats-StringGrid-Blöcken. }
procedure GregorianKalenderPosition(Jahr, Monat, Tag: Integer;
  out Spalte, Zeile: Integer);

{ 005D31EC: Datumsnormalisierer der Unit1. }
function DatumNormalisiertUnit1(const ADatum: AnsiString): AnsiString;
procedure OFBDatumNormalisieren(ALine: AnsiString; var AErgebnis: AnsiString);

{ 00550DA0: Datumsnormalisierer der Unit19 (Schwester von 00545A0C). }
function DatumNormalisiertUnit19(const ADatum: AnsiString): AnsiString;

{ 00550BFC: Grossbuchstaben inklusive deutscher Umlaute. }
function UmlautObercase(const AText: AnsiString): AnsiString;
procedure AhnenSoundex(const AnInput: AnsiString; var AResult: AnsiString);

{ 005D3A70: Alter aus Geburt/Taufe und Sterbedatum. }
function AltersText(gebtag, gebmonat, gebjahr: string;
  stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string): string;

{ 005D859C (TForm1.datcheck): reine Datum-Pruefung ohne Dialog. Liefert ''
  wenn alle drei Teile leer sind oder das Datum gueltig ist; sonst den
  originalen ShowMessage-Text. Der Host besitzt nur noch den Dialog. }
function DatumPruefMeldung(const p1, p2, p3: string): string;

{ 005D7C50 (sub_005D7C50): urspruengliche reine Wochentags-Berechnung.
  Ein im deutschen Format lesbares Datum "Tag.Monat.Jahr" ergibt 'So'..'Sa',
  ein nicht lesbares Datum ''. Kein Host-/View-Bezug; die Frames fragen die
  Wochentage ab und aktualisieren ihre eigenen Labels. }
function WochentagName(const ADatum: AnsiString): AnsiString;

implementation

function jahrFilterText(jahr: Integer): AnsiString;
begin
  Result := 'gebjahr<=' + IntToStr(jahr) + ' and taufjahr<=' + IntToStr(jahr);
end;

procedure RoemischeZahl(ANummer: Integer; var AErgebnis: AnsiString);
const
  Zehner: array[0..6] of AnsiString = ('', 'X', 'XX', 'XXX', 'XL', 'L', 'LX');
  Einer: array[0..9] of AnsiString =
    ('', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX');
begin
  if (ANummer < 0) or (ANummer > 60) then Exit;
  if ANummer = 0 then
    AErgebnis := ' '
  else if ANummer = 49 then
    { Historische Schreibweise des Originals. }
    AErgebnis := 'IL'
  else
    AErgebnis := Zehner[ANummer div 10] + Einer[ANummer mod 10];
end;

function GedcomDatumAufteilen(const AWert: string; out ATag, AMonat,
  AJahr: string; out AOriginalSichern: Boolean): Boolean;
const
  Monate: array[1..12] of string = ('JAN', 'FEB', 'MAR', 'APR', 'MAY',
    'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC');
var
  Teile: TStringList;
  I, Start, Anzahl, Monat, Tag, Jahr, Trennstelle: Integer;
  Modifikator, JahrText, TeilTag, TeilMonat, TeilJahr: string;
  EndTag, EndMonat, EndJahr: string;
  TeilVerlust: Boolean;

  function NurZiffern(const S: string): Boolean;
  var
    K: Integer;
  begin
    Result := S <> '';
    for K := 1 to Length(S) do
      if not (S[K] in ['0'..'9']) then
      begin
        Result := False;
        Exit;
      end;
  end;

  function Teiltext(AStart, AEnde: Integer): string;
  var
    K: Integer;
  begin
    Result := '';
    for K := AStart to AEnde do
    begin
      if Result <> '' then Result := Result + ' ';
      Result := Result + Teile[K];
    end;
  end;
begin
  Result := False;
  ATag := '';
  AMonat := '';
  AJahr := '';
  AOriginalSichern := False;
  if Trim(AWert) = '' then
  begin
    Result := True;
    Exit;
  end;
  Teile := TStringList.Create;
  try
    ExtractStrings([' ', #9], [], PChar(Trim(AWert)), Teile);
    if Teile.Count = 0 then Exit;
    if SameText(Teile[0], 'FROM') or SameText(Teile[0], 'BET') then
    begin
      Trennstelle := 0;
      for I := 1 to Teile.Count - 1 do
        if (SameText(Teile[0], 'FROM') and SameText(Teile[I], 'TO')) or
          (SameText(Teile[0], 'BET') and SameText(Teile[I], 'AND')) then
        begin
          Trennstelle := I;
          Break;
        end;
      if (Trennstelle = 0) and SameText(Teile[0], 'BET') then Exit;
      if Trennstelle = 0 then Trennstelle := Teile.Count;
      if Trennstelle <= 1 then Exit;
      if SameText(Teile[1], 'FROM') or SameText(Teile[1], 'BET') then Exit;
      if not GedcomDatumAufteilen(Teiltext(1, Trennstelle - 1), TeilTag,
        TeilMonat, TeilJahr, TeilVerlust) then Exit;
      if TeilVerlust or ((TeilTag <> '') and
        (StrToIntDef(TeilTag, 0) = 0)) then Exit;
      if Trennstelle < Teile.Count then
      begin
        if Trennstelle = Teile.Count - 1 then Exit;
        if SameText(Teile[Trennstelle + 1], 'FROM') or
          SameText(Teile[Trennstelle + 1], 'BET') then Exit;
        if not GedcomDatumAufteilen(Teiltext(Trennstelle + 1, Teile.Count - 1),
          EndTag, EndMonat, EndJahr, TeilVerlust) then Exit;
        if TeilVerlust or ((EndTag <> '') and
          (StrToIntDef(EndTag, 0) = 0)) then Exit;
      end;
      if SameText(Teile[0], 'FROM') then ATag := 'ab'
      else ATag := 'na';
      AMonat := TeilMonat;
      AJahr := TeilJahr;
      AOriginalSichern := True;
      Result := True;
      Exit;
    end;
    Start := 0;
    Modifikator := '';
    if SameText(Teile[0], 'BEF') then Modifikator := 'vo'
    else if SameText(Teile[0], 'AFT') then Modifikator := 'na'
    else if SameText(Teile[0], 'ABT') then Modifikator := 'um'
    else if SameText(Teile[0], 'CAL') then Modifikator := 'er'
    else if SameText(Teile[0], 'EST') then Modifikator := 'gs';
    if Modifikator <> '' then Inc(Start);
    Anzahl := Teile.Count - Start;
    if (Anzahl < 1) or (Anzahl > 3) then Exit;
    JahrText := Teile[Teile.Count - 1];
    if (Length(JahrText) > 4) or not NurZiffern(JahrText) then Exit;
    Jahr := StrToIntDef(JahrText, 0);
    if Jahr < 1 then Exit;
    Monat := 0;
    if Anzahl >= 2 then
    begin
      for I := 1 to 12 do
        if SameText(Teile[Teile.Count - 2], Monate[I]) then Monat := I;
      if Monat = 0 then Exit;
    end;
    Tag := 0;
    if Anzahl = 3 then
    begin
      if (Length(Teile[Start]) > 2) or not NurZiffern(Teile[Start]) then Exit;
      Tag := StrToIntDef(Teile[Start], 0);
      if (Tag < 1) or (Tag > DaysInAMonth(Jahr, Monat)) then Exit;
    end;
    AJahr := JahrText;
    if Monat > 0 then AMonat := Format('%.2d', [Monat]);
    if Modifikator <> '' then
    begin
      ATag := Modifikator;
      AOriginalSichern := Tag > 0;
    end
    else if Tag > 0 then ATag := Format('%.2d', [Tag]);
    Result := True;
  finally
    Teile.Free;
  end;
end;

function AltersText(gebtag, gebmonat, gebjahr: string;
  stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string): string;
var
  ok, ausTauf: Boolean;
  sT, sM, sJ: string;
  dT, dM, dJ: Integer;
begin
  Result := '';
  ausTauf := False;
  if Trim(gebjahr) = '' then
  begin
    gebtag := tauftag;
    gebmonat := taufmonat;
    gebjahr := taufjahr;
    ausTauf := True;
  end;
  sT := ''; sM := ''; sJ := '';
  ok := True;
  try
    StrToDate(gebtag + '.' + gebmonat + '.' + gebjahr);
  except
    ok := False;
  end;
  if ok then
    try
      StrToDate(sttag + '.' + stmonat + '.' + stjahr);
    except
      ok := False;
    end;
  if ok then
  begin
    dT := StrToInt(sttag) - StrToInt(gebtag);
    dM := StrToInt(stmonat) - StrToInt(gebmonat);
    dJ := StrToInt(stjahr) - StrToInt(gebjahr);
    if dT < 0 then
    begin
      Dec(dM);
      try
        dT := DaysInAMonth(StrToInt(gebjahr), StrToInt(gebmonat)) -
              StrToInt(gebtag) + StrToInt(sttag);
      except
      end;
    end;
    if dM < 0 then
    begin
      Dec(dJ);
      Inc(dM, 12);
    end;
    if dT > 0 then sT := IntToStr(dT) + ' T';
    if dM > 0 then sM := IntToStr(dM) + ' M ';
    if dJ > 0 then sJ := IntToStr(dJ) + ' J ';
    if ausTauf then
      Result := sJ
    else
      Result := sT + sM + sJ;
  end
  else
  begin
    if Trim(gebjahr) <> '' then
      if Trim(stjahr) <> '' then
        try
          Result := IntToStr(StrToInt(stjahr) - StrToInt(gebjahr)) + ' J';
        except
        end;
    if (Trim(gebtag) <> '') or (Trim(gebmonat) <> '') or
       (Trim(sttag) <> '') or (Trim(stmonat) <> '') then
      try
        Result := 'ca. ' + IntToStr(StrToInt(stjahr) - StrToInt(gebjahr)) + ' J';
      except
      end;
  end;
end;

procedure AhnenSoundex(const AnInput: AnsiString; var AResult: AnsiString);
  //005D34D8: Soundex. Der erste Buchstabe bleibt stehen, dann kommen
  //die Ziffern der Buchstabenklassen zu einem vierstelligen Code.

  function sdx_klasse(c: AnsiString): AnsiString;
  begin
    // c ist 1 Zeichen (mit ae/oe/ue schon ersetzt)
    if Pos(c, 'BPFV') > 0 then Result := '1'
    else if Pos(c, 'CGJKQSXZ') > 0 then Result := '2'
    else if Pos(c, 'DT') > 0 then Result := '3'
    else if c = 'L' then Result := '4'
    else if Pos(c, 'MN') > 0 then Result := '5'
    else if c = 'R' then Result := '6'
    else Result := '7';
  end;

var
  c: AnsiString;
  kl: AnsiString;
  o1: AnsiString;
  o2: AnsiString;
  i: Integer;
begin
  if AnInput = '' then
  begin
    AResult := '';
    Exit;
  end;
  c := UpperCase(Copy(AnInput, 1, 1));
  kl := ' ';
  if c = #228 then c := 'A';
  if c = #246 then c := 'O';
  if c = #252 then c := 'U';
  kl := sdx_klasse(c);
  AResult := c;
  o1 := '7';
  o2 := c;
  for i := 2 to Length(AnInput) do
  begin
    c := UpperCase(Copy(AnInput, i, 1));
    if c = o2 then Continue;
    kl := sdx_klasse(c);
    if kl <> o1 then
      AResult := AResult + kl;
    o1 := kl;
    o2 := c;
  end;
  while Length(AResult) < 4 do
    AResult := AResult + '0';
  AResult := Copy(AResult, 1, 4);
end;

function UmlautObercase(const AText: AnsiString): AnsiString;
var
  i: Integer;
  c: AnsiChar;
begin
  Result := '';
  for i := 1 to Length(AText) do
  begin
    c := AnsiChar(AText[i]);
    if (c = #$E4) or (c = #$F6) or (c = #$FC) then
    begin
      if c = #$E4 then
        Result := Result + #$C4
      else if c = #$F6 then
        Result := Result + #$D6
      else
        Result := Result + #$DC;
    end
    else
      Result := Result + UpperCase(string(c));
  end;
end;

function Zahl6(n: Integer): AnsiString;
var
  s: AnsiString;
begin
  s := '000000' + IntToStr(n);
  Result := Copy(s, Length(s) - 5, 6);
end;

function ZahlRechts6(n: Integer): AnsiString;
var
  s: AnsiString;
begin
  s := '      ' + IntToStr(n);
  Result := Copy(s, Length(s) - 5, 6);
end;

function Zahl25(wert: Extended): string;
begin
  { Exakt der Originalausdruck - 25 Leerzeichen, dann der Rohwert; RightStr
    schneidet bei Bedarf von links ab. FloatToStr nutzt bewusst den
    globalen Dezimaltrenner (im Original deutsch ','). }
  Result := RightStr('                         ' + FloatToStr(wert), 25);
end;

function GedcomVornamenNormalisieren(const AWert: string): string;
var
  Rest, Teil: string;
  Trennstelle: Integer;
begin
  if (Pos(',', AWert) = 0) and (Pos('/', AWert) = 0) then
  begin
    Result := AWert;
    Exit;
  end;
  Result := '';
  Rest := StringReplace(AWert, '/', ',', [rfReplaceAll]);
  repeat
    Trennstelle := Pos(',', Rest);
    if Trennstelle = 0 then
    begin
      Teil := Rest;
      Rest := '';
    end
    else
    begin
      Teil := Copy(Rest, 1, Trennstelle - 1);
      Delete(Rest, 1, Trennstelle);
    end;
    Teil := Trim(Teil);
    if Teil <> '' then
    begin
      if Result <> '' then Result := Result + ' ';
      Result := Result + Teil;
    end;
  until Trennstelle = 0;
end;

function GedcomDatum(const ATag, AMonat, AJahr: AnsiString): AnsiString;
var
  MonthNumber: Integer;
  MonthName: AnsiString;
  S, UpperDate: AnsiString;
begin
  MonthNumber := 0;
  try
    MonthNumber := StrToInt(AMonat);
  except
    { The original formatter handles nonnumeric/empty months through its
      exception path and falls back to the numeric dotted date. }
  end;

  MonthName := '';
  case MonthNumber of
    1: MonthName := 'JAN';
    2: MonthName := 'FEB';
    3: MonthName := 'MAR';
    4: MonthName := 'APR';
    5: MonthName := 'MAY';
    6: MonthName := 'JUN';
    7: MonthName := 'JUL';
    8: MonthName := 'AUG';
    9: MonthName := 'SEP';
    10: MonthName := 'OCT';
    11: MonthName := 'NOV';
    12: MonthName := 'DEC';
  end;

  S := Format('%2s', [ATag]) + ' ' + MonthName + ' ' + Format('%4s', [AJahr]);
  if MonthName = '' then
    S := Format('%2s', [ATag]) + '.' + Format('%2s', [AMonat]) + '.' +
      Format('%4s', [AJahr]);

  Result := '';
  if Pos('um*UM*ca*CA*VO*vo*na*NA*ER*er*GS*gs', ATag) = 0 then
    Result := S;

  UpperDate := UpperCase(S);
  if SameText(Trim(ATag), 'ab') then
  begin
    Result := 'FROM ';
    if MonthName <> '' then Result := Result + MonthName + ' ';
    Result := Result + AJahr;
  end
  else if Pos('UM', UpperDate) > 0 then
  begin
    try
      if StrToInt(AMonat) > 0 then
        Result := 'ABT ' + MonthName + ' ' + AJahr;
    except
      Result := 'ABT ' + AJahr;
    end;
  end
  else if Pos('CA', UpperDate) > 0 then
  begin
    try
      if StrToInt(AMonat) > 0 then
        Result := 'ABT ' + MonthName + ' ' + AJahr;
    except
      Result := 'ABT ' + AJahr;
    end;
  end
  else if Pos('VO', UpperDate) > 0 then
  begin
    try
      if StrToInt(AMonat) > 0 then
        Result := 'BEF ' + MonthName + ' ' + AJahr;
    except
      Result := 'BEF ' + AJahr;
    end;
  end
  else if Pos('NA', UpperDate) > 0 then
  begin
    try
      if StrToInt(AMonat) > 0 then
        Result := 'AFT ' + MonthName + ' ' + AJahr;
    except
      Result := 'AFT ' + AJahr;
    end;
  end
  else if Pos('GS', UpperDate) > 0 then
  begin
    try
      if StrToInt(AMonat) > 0 then
        Result := 'EST ' + MonthName + ' ' + AJahr;
    except
      Result := 'EST ' + AJahr;
    end;
  end
  else if Pos('ER', UpperDate) > 0 then
  begin
    try
      if StrToInt(AMonat) > 0 then
        Result := 'CAL ' + MonthName + ' ' + AJahr;
    except
      Result := 'CAL ' + AJahr;
    end;
  end
  else if Trim(ATag) = '' then
  begin
    Result := MonthName + ' ' + AJahr;
    if Trim(AMonat) = '' then
      Result := AJahr;
  end;
end;

procedure GregorianKalenderPosition(Jahr, Monat, Tag: Integer;
  out Spalte, Zeile: Integer);
var
  StartMonat, LaufMonat, LaufTag, LetzterTag, Wochentag: Integer;
begin
  if (Monat < 1) or (Monat > 12) or (Tag < 1) or
     (Tag > DaysInAMonth(Jahr, Monat)) then
    raise EConvertError.Create('Ungültiges gregorianisches Kalenderdatum');

  { Mirrors Kal's original grid orientation: weekday selects the row
    (Sunday=0 .. Saturday=6), while the column counts weeks. edi starts at
    1 for each grid, advances by two at each month start, and once after
    Saturdays. }
  StartMonat := ((Monat - 1) div 4) * 4 + 1;
  Spalte := 1;
  for LaufMonat := StartMonat to Monat do
  begin
    if LaufMonat = Monat then
      LetzterTag := Tag
    else
      LetzterTag := DaysInAMonth(Jahr, LaufMonat);

    for LaufTag := 1 to LetzterTag do
    begin
      if LaufTag = 1 then
        Inc(Spalte, 2);
      Wochentag := DayOfWeek(EncodeDate(Jahr, LaufMonat, LaufTag));
      if (LaufMonat = Monat) and (LaufTag = Tag) then
      begin
        Zeile := Wochentag - 1;
        Exit;
      end;
      if Wochentag = 7 then
        Inc(Spalte);
    end;
  end;
end;

procedure OFBDatumNormalisieren(ALine: AnsiString; var AErgebnis: AnsiString);
var
  I: Integer;
  S: AnsiString;
begin
  AErgebnis := ALine;
  S := ALine;
  if Trim(S) = '..' then
  begin
    AErgebnis := '';
    Exit;
  end;
  if Copy(S, 1, 2) = 'HK' then
  begin
    AErgebnis := 'HK ' + Copy(S, 4, 7);
    Exit;
  end;
  if Pos('vo.r', S) > 0 then
  begin
    AErgebnis := Copy(S, 1, 2) + Copy(S, 4, 1) + ' ' + RightStr(S, 4);
    Exit;
  end;
  if Pos('na.ch', S) > 0 then
  begin
    AErgebnis := Copy(S, 1, 2) + Copy(S, 4, 2) + ' ' + RightStr(S, 4);
    Exit;
  end;
  if Trim(S) = '' then Exit;
  AErgebnis := '';
  while (Length(S) > 0) and ((S[1] = '.') or (S[1] = ' ')) do
    S := Copy(S, 2, 9);
  AErgebnis := S;
  if (Length(S) > 0) and (S[1] > '9') then
  begin
    AErgebnis := '';
    for I := 1 to Length(S) do
      if S[I] <> '.' then
        AErgebnis := AErgebnis + S[I];
    if Length(AErgebnis) > 0 then
      for I := 1 to Length(AErgebnis) do
        if AErgebnis[I] < ':' then
        begin
          Insert(' ', AErgebnis, I);
          Break;
        end;
  end;
end;

function DatumNormalisiertUnit1(const ADatum: AnsiString): AnsiString;
var
  s: AnsiString;
  i: Integer;
begin
  Result := ADatum;
  if Trim(ADatum) = '..' then
  begin
    Result := '';
    Exit;
  end;
  if Copy(ADatum, 1, 2) = 'HK' then
  begin
    Result := 'HK ' + Copy(ADatum, 4, 7);
    Exit;
  end;
  if Pos('vo.r', ADatum) > 0 then
  begin
    Result := Copy(ADatum, 1, 2) + Copy(ADatum, 4, 1) + ' ' + RightStr(ADatum, 4);
    Exit;
  end;
  if Pos('na.ch', ADatum) > 0 then
  begin
    Result := Copy(ADatum, 1, 2) + Copy(ADatum, 4, 2) + ' ' + RightStr(ADatum, 4);
    Exit;
  end;
  if Trim(ADatum) = '' then
    Exit;
  s := ADatum;
  Result := '';
  while Pos(Copy(s, 1, 1) + '. ', s) > 0 do
    s := Copy(s, 2, 9);
  if s[1] > '9' then
  begin
    Result := '';
    for i := 1 to Length(s) do
      if s[i] <> '.' then
        Result := Result + s[i];
    for i := 1 to Length(Result) do
      if Result[i] < ':' then
      begin
        Insert(' ', Result, i);
        Break;
      end;
  end
  else
    Result := s;
end;

function DatumNormalisiertUnit19(const ADatum: AnsiString): AnsiString;
var
  s: AnsiString;
  i, n: Integer;
begin
  Result := ADatum;
  s := Trim(ADatum);
  if s = '..' then
  begin
    Result := '';
    Exit;
  end;
  if Copy(ADatum, 1, 2) = 'HK' then
  begin
    Result := 'HK ' + Copy(ADatum, 4, 7);
    Exit;
  end;
  if Pos('vo.r', ADatum) > 0 then
  begin
    Result := Copy(ADatum, 1, 2) + Copy(ADatum, 4, 1) + ' ' + RightStr(ADatum, 4);
    Exit;
  end;
  if Pos('na.ch', ADatum) > 0 then
  begin
    Result := Copy(ADatum, 1, 2) + Copy(ADatum, 4, 2) + ' ' + RightStr(ADatum, 4);
    Exit;
  end;
  s := Trim(ADatum);
  if s = '' then
    Exit;
  while Pos(Copy(s, 1, 1), '. ') > 0 do
    s := Copy(s, 2, 9);
  Result := s;
  if Length(ADatum) > 39 then
  begin
    Result := '';
    for i := 1 to Length(ADatum) do
      if ADatum[i] <> '.' then
        Result := Result + ADatum[i];
    n := Length(Result);
    for i := 1 to n do
    begin
      if AnsiChar(Result[i]) < ':' then
      begin
        Insert(' ', Result, i);
        Break;
      end;
    end;
  end;
end;

function DatumPruefMeldung(const p1, p2, p3: string): string;
var
  d: string;
begin
  Result := '';
  { Trim gilt je Teil; die Pruefung laeuft nur wenn mindestens ein Teil
    gefuellt ist. Konkateniert werden die ROHWERTE mit Punkten - genau wie
    im Original, ohne Normalisierer und ohne Ersetzen der Prefixe. }
  if (Trim(p1) = '') and (Trim(p2) = '') and (Trim(p3) = '') then
    Exit;
  d := p1 + '.' + p2 + '.' + p3;
  try
    StrToDate(d);
  except
    Result := 'Datum : ' + d + '   Okay ?';
  end;
end;

function WochentagName(const ADatum: AnsiString): AnsiString;
var
  Datum: TDateTime;
begin
  Result := '';
  try
    Datum := StrToDate(ADatum);
  except
    Exit;
  end;
  case DayOfWeek(Datum) of
    1: Result := 'So';
    2: Result := 'Mo';
    3: Result := 'Di';
    4: Result := 'Mi';
    5: Result := 'Do';
    6: Result := 'Fr';
    7: Result := 'Sa';
  end;
end;

end.
