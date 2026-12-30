unit DBParadoxDBWinUS0Comparator;

{$mode objfpc}{$H+}

interface

uses
  DBParadoxComparator;

type
  { Tested DBWINUS0 comparator: unsigned byte order with ASCII-only case folding. }
  TDBParadoxDBWinUS0Comparator = class(TInterfacedObject, IComparator)
  public
    function Compare(const ALeft, ARight: RawByteString;
      ACaseInsensitive: Boolean): ShortInt;
    function GetEncoding: Word;
    function GetCompName: string;
  end;

implementation

const
  MaximumInputLength = 255;

procedure ValidateInput(const Value: RawByteString);
var
  I: SizeInt;
begin
  if Length(Value) > MaximumInputLength then
    raise EDBParadoxComparatorError.Create(
      'DBWINUS0 comparator input exceeds 255 bytes.');
  for I := 1 to Length(Value) do
    if Value[I] = #0 then
      raise EDBParadoxComparatorError.Create(
        'DBWINUS0 comparator input contains NUL.');
end;

function ComparisonByte(Value: Byte; CaseInsensitive: Boolean): Byte;
begin
  if CaseInsensitive and (Value >= Ord('a')) and (Value <= Ord('z')) then
    Result := Value - (Ord('a') - Ord('A'))
  else
    Result := Value;
end;

function TDBParadoxDBWinUS0Comparator.Compare(
  const ALeft, ARight: RawByteString;
  ACaseInsensitive: Boolean): ShortInt;
var
  I, CommonLength: SizeInt;
  L, R: Byte;
begin
  ValidateInput(ALeft);
  ValidateInput(ARight);
  CommonLength := Length(ALeft);
  if Length(ARight) < CommonLength then
    CommonLength := Length(ARight);
  for I := 1 to CommonLength do
  begin
    L := ComparisonByte(Ord(ALeft[I]), ACaseInsensitive);
    R := ComparisonByte(Ord(ARight[I]), ACaseInsensitive);
    if L < R then Exit(-1);
    if L > R then Exit(1);
  end;
  if Length(ALeft) < Length(ARight) then Exit(-1);
  if Length(ALeft) > Length(ARight) then Exit(1);
  Result := 0;
end;

function TDBParadoxDBWinUS0Comparator.GetEncoding: Word;
begin
  Result := 1252;
end;

function TDBParadoxDBWinUS0Comparator.GetCompName: string;
begin
  Result := 'DBWINUS0';
end;

end.
