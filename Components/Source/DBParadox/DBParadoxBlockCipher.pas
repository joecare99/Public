unit DBParadoxBlockCipher;

{$mode objfpc}{$H+}

interface

uses
  SysUtils,base64;

type
  TBlockCipher = class
  private
    class var
      FEncryptionTableA: TBytes;
      FEncryptionTableB: TBytes;
      FEncryptionTableC: TBytes;

    class procedure ValidateBlock(const Block: TBytes); static;
    class procedure DecryptBlock(var Block: TBytes; Encryption: Cardinal;
      C, D: Byte; IncrementChunk: Boolean); static;
  public
    class constructor Create;

    class procedure DecryptDatabaseBlock(var Block: TBytes; Encryption: Cardinal;
      BlockNumber: Integer); static;
    class procedure EncryptDatabaseBlock(var Block: TBytes; Encryption: Cardinal;
      BlockNumber: Integer); static;
    class procedure DecryptMemoBlock(var Block: TBytes;
      Encryption: Cardinal); static;
    class procedure EncryptMemoBlock(var Block: TBytes;
      Encryption: Cardinal); static;
  end;

implementation

const
  BASE64_TABLE_A = 'sqUM3Tj+y1sMI+xqlT7VLSz3LTDqFZi0X4LTr/RMhBZ0FwURrNtDkZx3oDi+1o8lse5tgDcUqXpXOGwvpk98OHHUC1H2uUUhHWxNh26n5yENhfTOOoFqPtcypCOs6QGRsO3HRhKsFT3/G3s7uu4sLGimYmDtW4QzYWI5edTS62C4JR3b/zohmrDD92NS9SKU+bS3vp9UO87hPHPL6i1FAJ3CeOeWDxQ6pNwBZI3WWU45DxV98IyKxXgDSuj77xi0UjF50I6qw8bO7elCWtYtBseasThi2X5hdNJG3ssrDFkLZJ0cT7IGkZtjtbKp/a1aOPkTbp0tSwL5E29QyyEJ+g==';
  BASE64_TABLE_B = 'Yad5Ajc0b4EBwrKz1k0+AwZgmERGaBzrEEpbriJIJEKfVZDBfS9sQU6CVtgeMijG7bw8OumHO4+GCKP7pGKZ/1m53i1Ykxuxdiuq2SqsyvngtwURd6mO77W7JuqNGJv+x/hag/0ua4Qz+mnUdL/LxBmWP+Ul8qXVlfOgOdzkoX97SXrx7vd1CZFnlzjTiUcxHywOziDMnCMXkg/0E2RxyM09tM/hUFKvbSe2lDAEjFNL0k8hKWoa7Fx+UZoNheYdxYio3Z72X9q9bp1U217AgF24QGMVEqIMB61wFHIW0KZlNbrnq/zDyb4LsPVF4kxzCjZ4Q4uK8GbRAN984+hX1w==';
  BASE64_TABLE_C = '+QgDD61SENg5h/Dp17ySmhhT1Zzb1N2YXXC2Rha/LJCUsxyXHnRaqS60TEmRQ2UlrI8taAXh8QSLezM2MqEOctInH/MT7BSOHYEZsO4NKLKluqavyyEq/kRAYhq40M3GEQA9053g94kVarVmJqjJBtqe3O9shkhU8gKCgPskuX/PByljZ704NcGN9fSuXFY3IoiZRat4cYoSPrtelsrEIHp+1jo8dt8BwlVK5E3ZG6fqRwoLoliqUdFB4lkxyOhtziMJ5m/AL2Cf505ulaCTo974sYxrdwz/K0vHzHzDQvpQpO38fXO+4/00Wxe3MIRX9oN1eZvrxYVhT2k75WRfPw==';

{ TBlockCipher }
(*
function DecodeBase64(const Value: string): TBytes;
const
  Base64Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
var
  Index: SizeInt;
  ValueIndex: SizeInt;
  Accumulator: Cardinal;
  BitsAvailable: Integer;
  DecodedLength: SizeInt;
  CharacterIndex: Integer;
begin
  Result := nil;
  DecodedLength := (Length(Value) div 4) * 3;
  if (Length(Value) > 0) and (Value[Length(Value)] = '=') then
    DecodedLength := DecodedLength - 1;
  if (Length(Value) > 1) and (Value[Length(Value) - 1] = '=') then
    DecodedLength := DecodedLength - 1;
  SetLength(Result, DecodedLength);
  ValueIndex := 0;
  Accumulator := 0;
  BitsAvailable := 0;
  for Index := 1 to Length(Value) do
  begin
    if Value[Index] = '=' then
      Break;
    CharacterIndex := Pos(Value[Index], Base64Alphabet) - 1;
    if CharacterIndex < 0 then
      raise EConvertError.Create('Invalid Base64 encryption table.');
    Accumulator := (Accumulator shl 6) or Cardinal(CharacterIndex);
    Inc(BitsAvailable, 6);
    if BitsAvailable >= 8 then
    begin
      Dec(BitsAvailable, 8);
      if ValueIndex >= DecodedLength then
        raise EConvertError.Create('Invalid Base64 encryption table length.');
      Result[ValueIndex] := Byte(Accumulator shr BitsAvailable);
      Inc(ValueIndex);
    end;
  end;
  if ValueIndex <> DecodedLength then
    raise EConvertError.Create('Invalid Base64 encryption table length.');
end;
*)
function DecodeBase64(const Base64Str: string): TBytes;
var
  Raw: RawByteString;
begin
  Result:=nil;
  Raw := DecodeStringBase64(Base64Str);
  SetLength(Result, Length(Raw));
  if Length(Raw) > 0 then
    Move(Raw[1], Result[0], Length(Raw));
end;

class constructor TBlockCipher.Create;
begin
  FEncryptionTableA := DecodeBase64(BASE64_TABLE_A);
  FEncryptionTableB := DecodeBase64(BASE64_TABLE_B);
  FEncryptionTableC := DecodeBase64(BASE64_TABLE_C);
  if (Length(FEncryptionTableA) <> 256) or
    (Length(FEncryptionTableB) <> 256) or
    (Length(FEncryptionTableC) <> 256) then
    raise EConvertError.Create('Paradox encryption tables must each contain 256 bytes.');
end;

class procedure TBlockCipher.ValidateBlock(const Block: TBytes);
begin
  if (Length(Block) = 0) or (Length(Block) mod 256 <> 0) then
    raise EArgumentException.Create(
      'Paradox encrypted blocks must contain a non-empty multiple of 256 bytes.');
end;

class procedure TBlockCipher.DecryptDatabaseBlock(var Block: TBytes;
  Encryption: Cardinal; BlockNumber: Integer);
begin
  DecryptBlock(Block, Encryption, 0, Byte(BlockNumber), True);
end;

class procedure TBlockCipher.EncryptDatabaseBlock(var Block: TBytes;
  Encryption: Cardinal; BlockNumber: Integer);
var
  A, B: Byte;
  Encrypted: array[0..255] of Byte;
  ChunkIndex, ChunkOffset, Index, TableIndex: Integer;
begin
  ValidateBlock(Block);

  A := Byte(Encryption);
  B := Byte(Encryption shr 8);

  for ChunkIndex := 0 to (Length(Block) div 256) - 1 do
  begin
    ChunkOffset := ChunkIndex * 256;
    for Index := 0 to 255 do
    begin
      TableIndex := (FEncryptionTableC[Index] - Byte(BlockNumber)) and $FF;
      Encrypted[TableIndex] :=
        Block[ChunkOffset + Index] xor
        FEncryptionTableA[(Index + A) and $FF] xor
        FEncryptionTableB[(TableIndex + B) and $FF] xor
        FEncryptionTableC[(TableIndex + ChunkIndex) and $FF];
    end;

    Move(Encrypted[0], Block[ChunkOffset], 256);
  end;
end;

class procedure TBlockCipher.DecryptMemoBlock(var Block: TBytes;
  Encryption: Cardinal);
begin
  DecryptBlock(
    Block,
    Encryption,
    Byte((Encryption and $FF) + 1),
    Byte(((Encryption shr 8) and $FF) + 1),
    False);
end;

class procedure TBlockCipher.EncryptMemoBlock(var Block: TBytes;
  Encryption: Cardinal);
var
  A, B, C, D: Byte;
  Encrypted: array[0..255] of Byte;
  ChunkIndex, ChunkOffset, Index, TableIndex: Integer;
begin
  ValidateBlock(Block);

  A := Byte(Encryption);
  B := Byte(Encryption shr 8);
  C := Byte(A + 1);
  D := Byte(B + 1);

  for ChunkIndex := 0 to (Length(Block) div 256) - 1 do
  begin
    ChunkOffset := ChunkIndex * 256;
    for Index := 0 to 255 do
    begin
      TableIndex := (FEncryptionTableC[Index] - D) and $FF;
      Encrypted[TableIndex] :=
        Block[ChunkOffset + Index] xor
        FEncryptionTableA[(Index + A) and $FF] xor
        FEncryptionTableB[(TableIndex + B) and $FF] xor
        FEncryptionTableC[(TableIndex + C) and $FF];
    end;

    Move(Encrypted[0], Block[ChunkOffset], 256);
  end;
end;

class procedure TBlockCipher.DecryptBlock(var Block: TBytes;
  Encryption: Cardinal; C, D: Byte; IncrementChunk: Boolean);
var
  A, B, ChunkKey: Byte;
  Temporary: array[0..255] of Byte;
  ChunkIndex, ChunkOffset, Index, TableIndex: Integer;
begin
  ValidateBlock(Block);

  A := Byte(Encryption);
  B := Byte(Encryption shr 8);

  for ChunkIndex := 0 to (Length(Block) div 256) - 1 do
  begin
    ChunkOffset := ChunkIndex * 256;
    if IncrementChunk then
      ChunkKey := Byte(C + ChunkIndex)
    else
      ChunkKey := C;

    for Index := 0 to 255 do
    begin
      TableIndex := (FEncryptionTableC[Index] - D) and $FF;
      Temporary[Index] :=
        Block[ChunkOffset + TableIndex] xor
        FEncryptionTableA[(Index + A) and $FF] xor
        FEncryptionTableB[(TableIndex + B) and $FF] xor
        FEncryptionTableC[(TableIndex + ChunkKey) and $FF];
    end;

    Move(Temporary[0], Block[ChunkOffset], 256);
  end;
end;

end.
