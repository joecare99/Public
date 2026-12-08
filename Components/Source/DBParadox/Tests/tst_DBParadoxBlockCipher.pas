unit tst_DBParadoxBlockCipher;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry;

type
  TTestDBParadoxBlockCipher = class(TTestCase)
  published
    procedure DecryptsDatabaseConformanceBlock;
    procedure DecryptsCSharpDatabaseBlockVector;
    procedure EncryptsAndDecryptsMultipleDatabaseChunks;
    procedure DecryptsMemoConformanceBlock;
    procedure RejectsInvalidBlockSizes;
  end;

implementation

uses
  DBParadoxBlockCipher, DBParadoxConformanceVectors;

const
  EncryptionKey = $37A75081;

procedure AssertBytesEqual(ATest: TTestCase; const Expected, Actual: TBytes);
var
  Index: SizeInt;
begin
  ATest.CheckEquals(Length(Expected), Length(Actual));
  for Index := 0 to High(Expected) do
    ATest.CheckEquals(Integer(Expected[Index]), Integer(Actual[Index]),
      Format('Byte %d differs.', [Index]));
end;

function CreateTwoByteSequence: TBytes;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, 512);
  for Index := 0 to 255 do
  begin
    Result[Index] := Byte(Index);
    Result[Index + 256] := Byte(Index);
  end;
end;

procedure TTestDBParadoxBlockCipher.DecryptsDatabaseConformanceBlock;
var
  Encrypted, Expected: TBytes;
begin
  Encrypted := DecodeDBParadoxHex(
    ReadDBParadoxVector('database-block-encrypted'));
  Expected := DecodeDBParadoxHex(
    ReadDBParadoxVector('database-block-plaintext'));
  TBlockCipher.DecryptDatabaseBlock(Encrypted, EncryptionKey, 1);
  AssertBytesEqual(Self, Expected, Encrypted);
end;

procedure TTestDBParadoxBlockCipher.DecryptsCSharpDatabaseBlockVector;
var
  Encrypted: TBytes;
  Expected: TBytes;
begin
  Encrypted := DecodeDBParadoxHex(
    ReadDBParadoxVector('csharp-database-block-encrypted'));
  Expected := CreateTwoByteSequence;
  TBlockCipher.DecryptDatabaseBlock(Encrypted, EncryptionKey, 1);
  AssertBytesEqual(Self, Expected, Encrypted);
end;

procedure TTestDBParadoxBlockCipher.EncryptsAndDecryptsMultipleDatabaseChunks;
var
  Original, Encrypted: TBytes;
  Index: Integer;
begin
  SetLength(Original, 2048);
  for Index := 0 to High(Original) do
    Original[Index] := Byte(Index * 37);
  Encrypted := Copy(Original, 0, Length(Original));

  TBlockCipher.EncryptDatabaseBlock(Encrypted, EncryptionKey, 3);
  CheckFalse(CompareMem(@Original[0], @Encrypted[0], Length(Original)));
  TBlockCipher.DecryptDatabaseBlock(Encrypted, EncryptionKey, 3);
  AssertBytesEqual(Self, Original, Encrypted);
end;

procedure TTestDBParadoxBlockCipher.DecryptsMemoConformanceBlock;
var
  Encrypted, Expected: TBytes;
begin
  Encrypted := DecodeDBParadoxHex(
    ReadDBParadoxVector('memo-block-encrypted'));
  Expected := DecodeDBParadoxHex(
    ReadDBParadoxVector('memo-block-plaintext'));
  TBlockCipher.DecryptMemoBlock(Encrypted, EncryptionKey);
  AssertBytesEqual(Self, Expected, Encrypted);
end;

procedure TTestDBParadoxBlockCipher.RejectsInvalidBlockSizes;
var
  Invalid: TBytes;
  RaisedExpectedError: Boolean;
begin
  SetLength(Invalid, 255);
  RaisedExpectedError := False;
  try
    TBlockCipher.DecryptDatabaseBlock(Invalid, EncryptionKey, 1);
  except
    on E: EArgumentException do
      RaisedExpectedError := True;
  end;
  CheckTrue(RaisedExpectedError);
end;

initialization
  RegisterTest(TTestDBParadoxBlockCipher);

end.
