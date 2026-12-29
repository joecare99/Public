unit AHNHelpers;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

function UmlautObercase(const AText: string): string;
function DatumNormalisiertUnit1(const ADatum: string): string;
function jahrFilterText(jahr: Integer): string;

implementation

uses SysUtils, StrUtils, LazUTF8;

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
