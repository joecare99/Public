unit AHNHelpers;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

function UmlautObercase(const AText: string): string;
function DatumNormalisiertUnit1(const ADatum: string): string;
function jahrFilterText(jahr: Integer): string;
function Zahl6(n: Integer): AnsiString;
function ZahlRechts6(n: Integer): AnsiString;

{ Kommagetrennte Vornamen fuer Ahnenwin in Leerzeichen trennen. Auch ein
  Schraegstrich gilt als Trenner (GEDCOM reserviert "/" fuer den Nachnamen).
  Ohne Komma und Schraegstrich bleibt der Wert unveraendert; leere Teile
  werden verworfen und die verbleibenden Teile getrimmt. }
function GedcomVornamenNormalisieren(const AWert: string): string;

{ Deutsches Datum in ein GEDCOM-Datum umwandeln (tolerant gegenueber
  Modifikatoren wie um/ca/vo/na/gs/er und Zeitraeumen). }
function GedcomDatum(const ATag, AMonat, AJahr: AnsiString): AnsiString;

{ Tolerantes Zerlegen eines GEDCOM-Datums (Modifikatoren BEF/AFT/ABT/CAL/EST,
  Zeitraeume FROM..TO und BET..AND, Teil- und Jahresdaten). Liefert False
  fuer nicht abbildbare oder ungueltige Werte. }
function GedcomDatumAufteilen(const AWert: string; out ATag, AMonat,
  AJahr: string; out AOriginalSichern: Boolean): Boolean;

implementation

uses SysUtils, StrUtils, Classes, DateUtils, LazUTF8;

function jahrFilterText(jahr: Integer): string;
begin
  Result := 'gebjahr<=' + IntToStr(jahr) + ' and taufjahr<=' + IntToStr(jahr);
end;

function UmlautObercase(const AText: string): string;
begin
  { Portierung: Die Referenz arbeitet byteweise auf ANSI-Zeichen. Im Port
    sind die Texte UTF-8; deshalb wird die Unicode-fähige Umwandlung genutzt. }
  Result := UTF8UpperCase(AText);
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
    { Die Referenz behandelt nicht-numerische/leere Monate ueber ihren
      Ausnahmepfad und faellt auf das numerische Punktdatum zurueck. }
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

function DatumNormalisiertUnit1(const ADatum: string): string;
var
  s: string;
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

end.
