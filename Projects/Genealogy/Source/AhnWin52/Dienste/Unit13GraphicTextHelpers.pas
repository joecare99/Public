unit Unit13GraphicTextHelpers;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils;

function FormatGraphicPersonNumber(Value: Integer): string;
function UppercaseGraphicText(const Value: string): string;
function NormalizeGraphicLabel(const Value: string): string;

implementation

uses
  LazUTF8;

function FormatGraphicPersonNumber(Value: Integer): string;
var
  paddedValue: string;
begin
  paddedValue := '000000' + IntToStr(Value);
  Result := Copy(paddedValue, Length(paddedValue) - 5, 6);
end;

function UppercaseGraphicText(const Value: string): string;
begin
  Result := UTF8UpperCase(Value);
end;

function NormalizeGraphicLabel(const Value: string): string;
var
  workingValue, character: string;
  index: SizeInt;

  function LastCharacters(const Text: string; Count: SizeInt): string;
  var
    First: SizeInt;
  begin
    First := UTF8Length(Text) - Count + 1;
    if First < 1 then First := 1;
    Result := UTF8Copy(Text, First, Count);
  end;

begin
  Result := Value;
  if Trim(Value) = '..' then
  begin
    Result := '';
    Exit;
  end;

  if Copy(Value, 1, 2) = 'HK' then
  begin
    Result := 'HK ' + UTF8Copy(Value, 4, 7);
    Exit;
  end;

  if Pos('vo.r', Value) > 0 then
  begin
    Result := UTF8Copy(Value, 1, 2) + UTF8Copy(Value, 4, 1) + ' ' +
      LastCharacters(Value, 4);
    Exit;
  end;

  if Pos('na.ch', Value) > 0 then
  begin
    Result := UTF8Copy(Value, 1, 2) + UTF8Copy(Value, 4, 1) + ' ' +
      LastCharacters(Value, 4);
    Exit;
  end;

  if Trim(Value) = '' then
    Exit;

  workingValue := Value;
  while (Length(workingValue) > 0) and
    (Byte(workingValue[1]) in [Ord('.'), Ord(' ')]) do
    workingValue := UTF8Copy(workingValue, 2, 9);
  Result := workingValue;

  if (Length(workingValue) = 0) or
    (Byte(workingValue[1]) <= Ord('9')) then
    Exit;

  Result := '';
  for index := 1 to UTF8Length(workingValue) do
  begin
    character := UTF8Copy(workingValue, index, 1);
    if character <> '.' then Result := Result + character;
  end;

  for index := 1 to UTF8Length(Result) do
  begin
    character := UTF8Copy(Result, index, 1);
    if (Length(character) = 1) and (Byte(character[1]) < Ord(':')) then
    begin
      Result := UTF8Copy(Result, 1, index - 1) + ' ' +
        UTF8Copy(Result, index, UTF8Length(Result));
      Exit;
    end;
  end;
end;

end.
