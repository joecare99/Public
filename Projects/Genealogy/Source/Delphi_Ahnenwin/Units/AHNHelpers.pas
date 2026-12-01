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

{ 005D31EC: Datumsnormalisierer der Unit1. }
function DatumNormalisiertUnit1(const ADatum: AnsiString): AnsiString;

{ 00550DA0: Datumsnormalisierer der Unit19 (Schwester von 00545A0C). }
function DatumNormalisiertUnit19(const ADatum: AnsiString): AnsiString;

{ 00550BFC: Grossbuchstaben inklusive deutscher Umlaute. }
function UmlautObercase(const AText: AnsiString): AnsiString;

{ 005D3A70: Alter aus Geburt/Taufe und Sterbedatum. }
function AltersText(gebtag, gebmonat, gebjahr: string;
  stjahr, stmonat, sttag, taufjahr, taufmonat, tauftag: string): string;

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

end.
