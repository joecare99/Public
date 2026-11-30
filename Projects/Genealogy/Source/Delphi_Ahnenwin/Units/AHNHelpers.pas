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
  SysUtils, StrUtils;

{ 005D3148 / 00550AB8: Zahl auf sechs Stellen mit fuehrenden Nullen. }
function Zahl6(n: Integer): AnsiString;

{ 005D31EC: Datumsnormalisierer der Unit1. }
function DatumNormalisiertUnit1(const ADatum: AnsiString): AnsiString;

{ 00550DA0: Datumsnormalisierer der Unit19 (Schwester von 00545A0C). }
function DatumNormalisiertUnit19(const ADatum: AnsiString): AnsiString;

{ 00550BFC: Grossbuchstaben inklusive deutscher Umlaute. }
function UmlautObercase(const AText: AnsiString): AnsiString;

implementation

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
