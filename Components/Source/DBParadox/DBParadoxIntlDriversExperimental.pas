unit DBParadoxIntlDriversExperimental;

{$mode objfpc}{$H+}

interface

uses
  DBParadoxComparator;

type
  { Experimental models derived from synthetic BDE indexes. }
  TDBParadoxIntlExperimentalComparator = class(TInterfacedObject, IComparator)
  public
    function Compare(const ALeft, ARight: RawByteString;
      ACaseInsensitive: Boolean): ShortInt;
    function GetEncoding: Word;
    function GetCompName: string;
  end;

  TDBParadoxAnsiIntlExperimentalComparator = class(TInterfacedObject, IComparator)
  public
    function Compare(const ALeft, ARight: RawByteString;
      ACaseInsensitive: Boolean): ShortInt;
    function GetEncoding: Word;
    function GetCompName: string;
  end;

implementation

uses
  Math, SysUtils;

const
  IntlPrimaryHex =
    '00000102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E' +
    '1F202122232425262728292A2B2C2D2E2F303132333435363738393A3B3C3D3E' +
    '3F404142434445464748494A4B4C4D4E4F505152535455565758595C5D5E5F60' +
    '61404142434445464748494A4B4C4D4E4F505152535455565758596263646566' +
    '4254444040405A42444444484848405B4467684E4E4E5454584E54696A6B6C6D' +
    '40484E544D4D6E6F707172737475767778797A7B7C7D7E7F8081828384858687' +
    '88898A8B8C8D8E8F909192939495969798999A9B9C9D9E9FA0A1A2A3A4A5A6A7' +
    'A852A9AAABACADAEAFB0B1B2B3B4B5B6B7B8B9BABBBCBDBEBFC0C1C2C3C4C5C6';
  IntlSensitiveHex =
    '00000102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E' +
    '1F202122232425262728292A2B2C2D2E2F303132333435363738393A3B3C3D3E' +
    '3F44484B4E5457595B61636567696C7276787A7C7F84888A8C8F919495969798' +
    '994047494D4F56585A5C626466686A6E7577797B7E8087898B8D909A9B9C9D9E' +
    '4C8551434542924A5350525D605F4693559FA071737083828E7486A1A2A3A4A5' +
    '415E6F816B6DA6A7A8A9AAABACADAEAFB0B1B2B3B4B5B6B7B8B9BABBBCBDBEBF' +
    'C0C1C2C3C4C5C6C7C8C9CACBCCCDCECFD0D1D2D3D4D5D6D7D8D9DADBDCDDDEDF' +
    'E07DE1E2E3E4E5E6E7E8E9EAEBECEDEEEFF0F1F2F3F4F5F6F7F8F9FAFBFCFDFE';
  IntlInsensitiveHex =
    '00000102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E' +
    '1F202122232425262728292A2B2C2D2E2F303132333435363738393A3B3C3D3E' +
    '3F404243454648494A4B4C4D4E4F505254555657595A5C5D5E5F606263646566' +
    '67404243454648494A4B4C4D4E4F505254555657595A5C5D5E5F6068696A6B6C' +
    '445B4640414061444646464B4B4B4161476D6D5253525A5A5F535B6E6F707172' +
    '404B525A5151737475767778797A7B7C7D7E7F808182838485868788898A8B8C' +
    '8D8E8F909192939495969798999A9B9C9D9E9FA0A1A2A3A4A5A6A7A8A9AAABAC' +
    'AD58AEAFB0B1B2B3B4B5B6B7B8B4B9BABBBCBDBEBFC0C1C2C3C4C5C6C7C8C9CA';
  AnsiIntlPrimaryHex =
    '00000102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E' +
    '1F202122232425262728292A2B2C2D2E2F303132333435363738393A3B3C3D3E' +
    '3F404142434445464748494A4B4C4D4E4F505152535455565758595C5D5E5F60' +
    '61404142434445464748494A4B4C4D4E4F505152535455565758596263646566' +
    'A3A4696A6B6C6D6E6F70717273A5A6A7A87475767778797A7B7C7D7E7FA9AA80' +
    '8182838485868788898A8B8C8D8E8F909192939495969798999A9B9C9D9E9FA0' +
    '40404040405B68424444444448484848434D4E4E4E4E4EA14E54545454585352' +
    '40404040405A67424444444448484848434D4E4E4E4E4EA24E54545454585358';
  AnsiIntlSensitiveHex =
    '00000102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E' +
    '1F202122232425262728292A2B2C2D2E2F303132333435363738393A3B3C3D3E' +
    '3F454D50545B6163656B717375777A828B8D8F91949BA2A4A6AAADB0B1B2B3B4' +
    'B5404C4E52566062646670727476787C8A8C8E909397A1A3A5A7ACB6B7B8B9BA' +
    'F7F8BDBEBFC0C1C2C3C4C5C6C7F9FAFBFCC8C9CACBCCCDCECFD0D1D2D3FDFED4' +
    'D5D6D7D8D9DADBDCDDDEDFE0E1E2E3E4E5E6E7E8E9EAEBECEDEEEFF0F1F2F3F4' +
    '474648494BAFBC515E5D5F5C6E6D6F6C557B8483858689F5879D9C9EA0AB9692' +
    '424143444AAEBB4F59585A5769686A6753797E7D7F8088F68199989A9FA995A8';
  AnsiIntlInsensitiveHex =
    '00000102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E' +
    '1F202122232425262728292A2B2C2D2E2F303132333435363738393A3B3C3D3E' +
    '3F404647494B5051525358595A5B5C5E656667686A6C717273747678797A7B7C' +
    '7D404647494B5051525358595A5B5C5E656667686A6C71727374767E7F808182' +
    'BEBF8485868788898A8B8C8D8EC0C1C2C38F909192939495969798999AC4C59B' +
    '9C9D9E9FA0A1A2A3A4A5A6A7A8A9AAABACADAEAFB0B1B2B3B4B5B6B7B8B9BABB' +
    '42414344457783484E4D4F4C565557544A5D605F616264BC636E6D6F70756B69' +
    '40404044457783484B4B4B4B535353534A5D5E5E5E6264BD636C6C6C70746B74';

type
  TRankTable = array[0..255] of Byte;
  TPrimaryWeights = array[1..510] of Byte;

var
  IntlPrimaryRank, IntlSensitiveRank, IntlInsensitiveRank: TRankTable;
  AnsiIntlPrimaryRank, AnsiIntlSensitiveRank,
    AnsiIntlInsensitiveRank: TRankTable;

procedure LoadRanks(const Hex: string; out Ranks: TRankTable);
var
  I: SizeInt;
begin
  if Length(Hex) <> 512 then
    raise Exception.Create('An experimental intl rank table is malformed.');
  for I := Low(Ranks) to High(Ranks) do
    Ranks[I] := Byte(StrToInt('$' + Copy(Hex, I * 2 + 1, 2)));
end;

procedure BuildPrimary(const Value: RawByteString; const PrimaryRank: TRankTable;
  IsAnsiIntl: Boolean; out Weights: TPrimaryWeights; out Count: SizeInt);
var
  I: SizeInt;
  C, First, Second: Byte;
begin
  if Length(Value) > 255 then
    raise EDBParadoxComparatorError.Create(
      'Experimental intl input exceeds 255 bytes.');
  Count := 0;
  for I := 1 to Length(Value) do
  begin
    C := Ord(Value[I]);
    if C = 0 then
      raise EDBParadoxComparatorError.Create(
        'Experimental intl input contains NUL.');
    First := C;
    Second := 0;
    if IsAnsiIntl then
    begin
      case C of
        $C4, $E4: begin First := Ord('a'); Second := Ord('e'); end;
        $D6, $F6: begin First := Ord('o'); Second := Ord('e'); end;
        $DC, $FC: begin First := Ord('u'); Second := Ord('e'); end;
        $DF: begin First := Ord('s'); Second := Ord('s'); end;
        $DE, $FE: begin First := Ord('t'); Second := Ord('h'); end;
      end;
    end
    else
    begin
      case C of
        $81, $9A: begin First := Ord('u'); Second := Ord('e'); end;
        $84, $8E: begin First := Ord('a'); Second := Ord('e'); end;
        $94, $99: begin First := Ord('o'); Second := Ord('e'); end;
        $E1: begin First := Ord('s'); Second := Ord('s'); end;
      end;
    end;
    Inc(Count);
    Weights[Count] := First;
    if Second <> 0 then
    begin
      Inc(Count);
      Weights[Count] := Second;
    end;
  end;
end;

function ComparePrimaryByte(ALeft, ARight: Byte; ACaseInsensitive,
  IsAnsiIntl: Boolean; const PrimaryRank: TRankTable): ShortInt;
begin
  if ACaseInsensitive then
  begin
    // These are the context-matrix differences from the primary rank table.
    if IsAnsiIntl then
    begin
      if ((ALeft = $C5) and (ARight = $E5)) or
        ((ALeft = $E5) and (ARight = $C5)) or
        ((ALeft = $C6) and (ARight = $E6)) or
        ((ALeft = $E6) and (ARight = $C6)) then
        Exit(0);
    end
    else
    begin
      if ((ALeft = $86) and (ARight = $8F)) or
        ((ALeft = $8F) and (ARight = $86)) or
        ((ALeft = $91) and (ARight = $92)) or
        ((ALeft = $92) and (ARight = $91)) or
        ((ALeft = $E8) and (ARight = $ED)) or
        ((ALeft = $ED) and (ARight = $E8)) then
        Exit(0);
      if ((ALeft >= $E9) and (ALeft <= $EC) and (ARight = $ED)) then
        Exit(1);
      if ((ARight >= $E9) and (ARight <= $EC) and (ALeft = $ED)) then
        Exit(-1);
    end;
  end;
  if PrimaryRank[ALeft] < PrimaryRank[ARight] then Exit(-1);
  if PrimaryRank[ALeft] > PrimaryRank[ARight] then Exit(1);
  Result := 0;
end;

function CompareWithRanks(const ALeft, ARight: RawByteString;
  ACaseInsensitive, IsAnsiIntl: Boolean; const PrimaryRank, SensitiveRank,
  InsensitiveRank: TRankTable): ShortInt;
var
  LeftWeights, RightWeights: TPrimaryWeights;
  LeftCount, RightCount, I: SizeInt;
  L, R: Byte;
begin
  BuildPrimary(ALeft, PrimaryRank, IsAnsiIntl, LeftWeights, LeftCount);
  BuildPrimary(ARight, PrimaryRank, IsAnsiIntl, RightWeights, RightCount);
  I := 1;
  while (I <= LeftCount) and (I <= RightCount) do
  begin
    L := LeftWeights[I];
    R := RightWeights[I];
    Result := ComparePrimaryByte(L, R, ACaseInsensitive, IsAnsiIntl,
      PrimaryRank);
    if Result <> 0 then Exit;
    Inc(I);
  end;
  if LeftCount < RightCount then Exit(-1);
  if LeftCount > RightCount then Exit(1);
  for I := 1 to Min(Length(ALeft), Length(ARight)) do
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
  end;
  if Length(ALeft) < Length(ARight) then Exit(-1);
  if Length(ALeft) > Length(ARight) then Exit(1);
  Result := 0;
end;

function TDBParadoxIntlExperimentalComparator.Compare(
  const ALeft, ARight: RawByteString; ACaseInsensitive: Boolean): ShortInt;
begin
  Result := CompareWithRanks(ALeft, ARight, ACaseInsensitive, False,
    IntlPrimaryRank, IntlSensitiveRank, IntlInsensitiveRank);
end;

function TDBParadoxIntlExperimentalComparator.GetEncoding: Word;
begin
  Result := 437;
end;

function TDBParadoxIntlExperimentalComparator.GetCompName: string;
begin
  Result := 'intl-experimental';
end;

function TDBParadoxAnsiIntlExperimentalComparator.Compare(
  const ALeft, ARight: RawByteString; ACaseInsensitive: Boolean): ShortInt;
begin
  Result := CompareWithRanks(ALeft, ARight, ACaseInsensitive, True,
    AnsiIntlPrimaryRank, AnsiIntlSensitiveRank, AnsiIntlInsensitiveRank);
end;

function TDBParadoxAnsiIntlExperimentalComparator.GetEncoding: Word;
begin
  Result := 1252;
end;

function TDBParadoxAnsiIntlExperimentalComparator.GetCompName: string;
begin
  Result := 'ANSIINTL-experimental';
end;

initialization
  LoadRanks(IntlPrimaryHex, IntlPrimaryRank);
  LoadRanks(IntlSensitiveHex, IntlSensitiveRank);
  LoadRanks(IntlInsensitiveHex, IntlInsensitiveRank);
  LoadRanks(AnsiIntlPrimaryHex, AnsiIntlPrimaryRank);
  LoadRanks(AnsiIntlSensitiveHex, AnsiIntlSensitiveRank);
  LoadRanks(AnsiIntlInsensitiveHex, AnsiIntlInsensitiveRank);

end.
