unit AHNHelpers;

{-------------------------------------------------------------------------------
  AHNHelpers - oeffentliche, reine Helfer der Rekonstruktion.

  Die Implementierungen sind 1:1 aus den lokalen Helfern der Originale
  uebernommen (Adressen in den Kommentaren). Es gibt bewusst TWO
  Datums-Normalisierer: der von Unit1 (005D31EC) und der von Unit19
  (00550DA0) unterscheiden sich in der Prefix- und Laengen-Pruefung.
  Das Zusammenfuehren wuerde das Verhalten aendern.

  Diese Unit bildet zusammen mit AHNGlobals die Model-/Service-Schicht
  fuer die ViewModels (siehe docs\Architecture.md).
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, StrUtils, DateUtils;

{ 005D3148 / 00550AB8: Zahl auf sechs Stellen mit fuehrenden Nullen. }
function Zahl6(n: Integer): AnsiString;

{ 005D39D8: Zahl auf 25 Stellen mit fuehrenden Leerzeichen; laengere
  Strings werden von links abgeschnitten. }
function Zahl25(wert: Extended): string;

{ 00582C24: deutsches Datum in ein GEDCOM-Datum umwandeln. }
function GedcomDatum(const ATag, AMonat, AJahr: AnsiString): AnsiString;

{ Position eines Kalendertages in den vier-Monats-StringGrid-Blöcken. }
procedure GregorianKalenderPosition(Jahr, Monat, Tag: Integer;
  out Spalte, Zeile: Integer);

{ 005D31EC: Datumsnormalisierer der Unit1. }
function DatumNormalisiertUnit1(const ADatum: AnsiString): AnsiString;

{ 00550DA0: Datumsnormalisierer der Unit19 (Schwester von 00545A0C). }
function DatumNormalisiertUnit19(const ADatum: AnsiString): AnsiString;

{ 00550BFC: Grossbuchstaben inklusive deutscher Umlaute. }
function UmlautObercase(const AText: AnsiString): AnsiString;

{ 005D3A70: Alter aus Geburt/Taufe und Sterbedatum. }
function AltersText(gebtag, gebmonat, gebjahr: string;
  stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string): string;

{ 005D859C (TForm1.datcheck): reine Datum-Pruefung ohne Dialog. Liefert ''
  wenn alle drei Teile leer sind oder das Datum gueltig ist; sonst den
  originalen ShowMessage-Text. Der Host besitzt nur noch den Dialog. }
function DatumPruefMeldung(const p1, p2, p3: string): string;

{ 005D7C50 (sub_005D7C50): reine Wochentags-Berechnung des Hauptformulars.
  Ein im deutschen Format lesbares Datum "Tag.Monat.Jahr" ergibt 'So'..'Sa',
  ein nicht lesbares Datum ''. Kein Host-/View-Bezug; die sieben wrappers
  wt33..wt39 behalten Lesezugriff und Label-Sichtbarkeit. }
function WochentagName(const ADatum: AnsiString): AnsiString;

implementation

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
        { @LStrCatN(3) setzt das Ergebnis NEU - nicht anhaengen. }
        Result := 'ca. ' + IntToStr(StrToInt(stjahr) - StrToInt(gebjahr)) + ' J';
      except
      end;
  end;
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

function Zahl25(wert: Extended): string;
begin
  { Exakt der Originalausdruck - 25 Leerzeichen, dann der Rohwert; RightStr
    schneidet bei Bedarf von links ab. FloatToStr nutzt bewusst den
    globalen Dezimaltrenner (im Original deutsch ','). }
  Result := RightStr('                         ' + FloatToStr(wert), 25);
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
  if Pos('UM', UpperDate) > 0 then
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
  d: TDateTime;
begin
  Result := '';
  try
    d := StrToDate(ADatum);
  except
    Exit;
  end;
  { DayOfWeek aus DateUtils: 1 = Sonntag .. 7 = Samstag - exakt die
    Originalabbildung, nur ohne den var-Parameter des Hosts. }
  case DayOfWeek(d) of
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
