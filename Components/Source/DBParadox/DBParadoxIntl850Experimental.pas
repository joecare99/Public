unit DBParadoxIntl850Experimental;

{$mode objfpc}{$H+}

interface

uses
  DBParadoxComparator;

type
  { Experimental synthetic-BDE model; not a verified index comparator. }
  TDBParadoxIntl850ExperimentalComparator = class(TInterfacedObject, IComparator)
  public
    function Compare(const ALeft, ARight: RawByteString;
      ACaseInsensitive: Boolean): ShortInt;
    function GetEncoding: Word;
    function GetCompName: string;
  end;

implementation

{ Empirical ranks from synthetic BDE alpha indexes, not a complete specification. }
const
  PrimaryRank: array[0..255] of Byte = (
      0,   0,   1,   2,   3,   4,   5,   6,   7,   8,   9,  10,  11,  12,  13,  14,
     15,  16,  17,  18,  19,  20,  21,  22,  23,  24,  25,  26,  27,  28,  29,  30,
     31,  32,  33,  34,  35,  36,  37,  38,  39,  40,  41,  42,  43,  44,  45,  46,
     47,  48,  49,  50,  51,  52,  53,  54,  55,  56,  57,  58,  59,  60,  61,  62,
     63,  64,  65,  66,  67,  68,  69,  70,  71,  72,  73,  74,  75,  76,  77,  78,
     79,  80,  81,  82,  83,  84,  85,  86,  87,  88,  89,  90,  91,  92,  93,  94,
     95,  64,  65,  66,  67,  68,  69,  70,  71,  72,  73,  74,  75,  76,  77,  78,
     79,  80,  81,  82,  83,  84,  85,  86,  87,  88,  89,  96,  97,  98,  99, 100,
     66,  84,  68,  64,  64,  64,  64,  66,  68,  68,  68,  72,  72,  72,  64,  64,
     68,  64,  64,  78,  78,  78,  84,  84,  88,  78,  84,  78, 101,  78, 102, 103,
     64,  72,  78,  84,  77,  77,  64,  78, 104, 105, 106, 107, 108, 109, 110, 111,
    112, 113, 114, 115, 116,  64,  64,  64, 117, 118, 119, 120, 121, 122, 123, 124,
    125, 126, 127, 128, 129, 130,  64,  64, 131, 132, 133, 134, 135, 136, 137, 138,
     67,  67,  68,  68,  68, 139,  72,  72,  72, 140, 141, 142, 143, 144,  72, 145,
     78,  82,  78,  78,  78,  78, 146,  83,  83,  84,  84,  84,  88,  88, 147, 148,
    149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164
  );
  SensitiveRank: array[0..255] of Byte = (
      0,   0,   1,   2,   3,   4,   5,   6,   7,   8,   9,  10,  11,  12,  13,  14,
     15,  16,  17,  18,  19,  20,  21,  22,  23,  24,  25,  26,  27,  28,  29,  30,
     31,  32,  33,  34,  35,  36,  37,  38,  39,  40,  41,  42,  43,  44,  45,  46,
     47,  48,  49,  50,  51,  52,  53,  54,  55,  56,  57,  58,  59,  60,  61,  62,
     63,  72,  82,  85,  89,  96, 102, 104, 106, 112, 118, 120, 122, 124, 127, 136,
    145, 147, 149, 151, 154, 161, 168, 170, 172, 176, 179, 180, 181, 182, 183, 184,
    185,  64,  81,  83,  87,  91, 101, 103, 105, 107, 117, 119, 121, 123, 125, 129,
    144, 146, 148, 150, 153, 157, 167, 169, 171, 173, 178, 186, 187, 188, 189, 190,
     86, 165,  93,  69,  79,  68,  70,  84,  95,  92,  94, 108, 111, 110,  80,  77,
     98,  66,  73, 133, 142, 132, 160, 159, 174, 143, 166, 135, 191, 141, 192, 193,
     67, 109, 131, 158, 126, 128,  65, 130, 194, 195, 196, 197, 198, 199, 200, 201,
    202, 203, 204, 205, 206,  74,  76,  75, 207, 208, 209, 210, 211, 212, 213, 214,
    215, 216, 217, 218, 219, 220,  71,  78, 221, 222, 223, 224, 225, 226, 227, 228,
     88,  90, 100,  97,  99, 229, 114, 116, 113, 230, 231, 232, 233, 234, 115, 235,
    137, 152, 139, 138, 134, 140, 236, 155, 156, 162, 164, 163, 175, 177, 237, 238,
    239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254
  );
  InsensitiveRank: array[0..255] of Byte = (
      0,   0,   1,   2,   3,   4,   5,   6,   7,   8,   9,  10,  11,  12,  13,  14,
     15,  16,  17,  18,  19,  20,  21,  22,  23,  24,  25,  26,  27,  28,  29,  30,
     31,  32,  33,  34,  35,  36,  37,  38,  39,  40,  41,  42,  43,  44,  45,  46,
     47,  48,  49,  50,  51,  52,  53,  54,  55,  56,  57,  58,  59,  60,  61,  62,
     63,  65,  73,  74,  76,  78,  83,  84,  85,  86,  91,  92,  93,  94,  95,  98,
    105, 106, 107, 108, 110, 112, 117, 118, 119, 120, 122, 123, 124, 125, 126, 127,
    128,  65,  73,  74,  76,  78,  83,  84,  85,  86,  91,  92,  93,  94,  95,  98,
    105, 106, 107, 108, 110, 112, 117, 118, 119, 120, 122, 129, 130, 131, 132, 133,
     75, 116,  80,  69,  72,  68,  70,  75,  82,  79,  81,  87,  90,  89,  72,  70,
     80,  66,  66, 101, 104, 100, 115, 114, 120, 104, 116, 103, 134, 103, 135, 136,
     67,  88,  99, 113,  96,  96,  64,  97, 137, 138, 139, 140, 141, 142, 143, 144,
    145, 146, 147, 148, 149,  67,  69,  68, 150, 151, 152, 153, 154, 155, 156, 157,
    158, 159, 160, 161, 162, 163,  71,  71, 164, 165, 166, 167, 168, 169, 170, 171,
     77,  77,  82,  79,  81, 172,  88,  90,  87, 173, 174, 175, 176, 177,  89, 178,
     99, 109, 101, 100, 102, 102, 179, 111, 111, 113, 115, 114, 121, 121, 180, 181,
    182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197
  );

type
  TPrimaryWeights = array[1..510] of Byte;

procedure MakePrimary(const Value: RawByteString; out Weights: TPrimaryWeights;
  out Count: SizeInt);
var
  I: SizeInt;
  First, Second, C: Byte;
begin
  if Length(Value) > 255 then
    raise EDBParadoxComparatorError.Create('Experimental intl850 input exceeds 255 bytes.');
  Count := 0;
  for I := 1 to Length(Value) do
  begin
    C := Ord(Value[I]);
    if C = 0 then
      raise EDBParadoxComparatorError.Create('Experimental intl850 input contains NUL.');
    First := C;
    Second := 0;
    case C of
      $81, $9A: begin First := Ord('u'); Second := Ord('e'); end;
      $84, $8E: begin First := Ord('a'); Second := Ord('e'); end;
      $94, $99: begin First := Ord('o'); Second := Ord('e'); end;
      $E1: begin First := Ord('s'); Second := Ord('s'); end;
      $E7, $E8: begin First := Ord('t'); Second := Ord('h'); end;
    end;
    Inc(Count);
    Weights[Count] := PrimaryRank[First];
    if Second <> 0 then
    begin
      Inc(Count);
      Weights[Count] := PrimaryRank[Second];
    end;
  end;
end;

function TDBParadoxIntl850ExperimentalComparator.Compare(
  const ALeft, ARight: RawByteString; ACaseInsensitive: Boolean): ShortInt;
var
  LeftWeights, RightWeights: TPrimaryWeights;
  LeftCount, RightCount, I: SizeInt;
  L, R: Byte;
begin
  MakePrimary(ALeft, LeftWeights, LeftCount);
  MakePrimary(ARight, RightWeights, RightCount);
  I := 1;
  while (I <= LeftCount) and (I <= RightCount) do
  begin
    if LeftWeights[I] < RightWeights[I] then Exit(-1);
    if LeftWeights[I] > RightWeights[I] then Exit(1);
    Inc(I);
  end;
  if LeftCount < RightCount then Exit(-1);
  if LeftCount > RightCount then Exit(1);

  I := 1;
  while (I <= Length(ALeft)) and (I <= Length(ARight)) do
  begin
    if ACaseInsensitive then
    begin
      L := InsensitiveRank[Ord(ALeft[I])];
      R := InsensitiveRank[Ord(ARight[I])];
    end
    else
    begin
      L := SensitiveRank[Ord(ALeft[I])];
      R := SensitiveRank[Ord(ARight[I])];
    end;
    if L < R then Exit(-1);
    if L > R then Exit(1);
    Inc(I);
  end;
  if Length(ALeft) < Length(ARight) then Exit(-1);
  if Length(ALeft) > Length(ARight) then Exit(1);
  Result := 0;
end;

function TDBParadoxIntl850ExperimentalComparator.GetEncoding: Word;
begin
  Result := 850;
end;

function TDBParadoxIntl850ExperimentalComparator.GetCompName: string;
begin
  Result := 'intl850-experimental';
end;

end.
