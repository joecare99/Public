unit tst_DBParadoxMemo;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestDBParadoxMemo = class(TTestCase)
  published
    procedure InlineCP1252CRLFAndNull;
    procedure DecodesDistinctLegacyCodePages;
    procedure PacksEncryptedSuballocatedBlocksLikeCSharp;
    procedure RoundTripsAllocationBoundaryAndLargeBinaryValues;
    procedure RejectsInvalidReferences;
  end;

implementation

uses
  SysUtils, DBParadoxMemo;

procedure TTestDBParadoxMemo.DecodesDistinctLegacyCodePages;
begin
  CheckTrue(DecodeDBParadoxMemoTextCodePage([$9B], 437) = WideChar($00A2));
  CheckTrue(DecodeDBParadoxMemoTextCodePage([$BD], 850) = WideChar($00A2));
  CheckTrue(DecodeDBParadoxMemoTextCodePage([$A2], 1252) = WideChar($00A2));
  CheckTrue(DecodeDBParadoxMemoTextCodePage([$BD], 437) <> WideChar($00A2));
  CheckTrue(DecodeDBParadoxMemoTextCodePage([$BD], 1252) <> WideChar($00A2));
end;

procedure TTestDBParadoxMemo.InlineCP1252CRLFAndNull;
var
  Writer: TDBParadoxMemoWriter;
  Ref, Bytes: TBytes;
begin
  Writer := TDBParadoxMemoWriter.Create(TBytes(nil), 0);
  try
    Ref := Writer.EncodeText(UnicodeString(WideChar($20AC)) + #9#10 +
      WideChar($00E4) + #13 + 'x'#13#10'y', 21, 'Note');
    Bytes := ReadDBParadoxMemoValue(nil, Ref);
    CheckEquals(11, Length(Bytes));
    CheckTrue(CompareMem(@Bytes[0], @Ref[0], 11));
    CheckEquals($80, Bytes[0]);
    CheckEquals($E4, Bytes[4]);
    CheckTrue(DecodeDBParadoxMemoText(Bytes) = UnicodeString(WideChar($20AC)) +
      #9#13#10 + WideChar($00E4) + #13#10'x'#13#10'y');
    CheckEquals(11, Ref[15]);
    CheckTrue(IsDBParadoxMemoNull(Writer.EncodeText('', 20, 'Note')));
    CheckTrue(IsDBParadoxMemoNull(Writer.EncodeBinary(nil, 20, 'Blob')));
    CheckFalse(Writer.Changed);
    CheckEquals(0, Length(Writer.CopyMemoFile));
  finally
    Writer.Free;
  end;
end;

procedure TTestDBParadoxMemo.PacksEncryptedSuballocatedBlocksLikeCSharp;
const
  Key = $00005A93;
var
  Writer: TDBParadoxMemoWriter;
  Encrypted, Data: TBytes;
  Refs: array[0..199] of TBytes;
  Index: Integer;
begin
  Writer := TDBParadoxMemoWriter.Create(NewDBParadoxMemoImage(Key), Key);
  try
    for Index := Low(Refs) to High(Refs) do
      Refs[Index] := Writer.EncodeText(UnicodeString(Format('memo-value-%.3d',
        [Index])), 20, 'Note');
    Encrypted := Writer.CopyMemoFile;
    Data := DecryptDBParadoxMemo(Encrypted, Key);
    CheckEquals(5 * 4096, Length(Data));
    CheckFalse(CompareMem(@Data[0], @Encrypted[0], Length(Data)));
    for Index := 1 to 4 do
    begin
      CheckEquals(3, Data[Index * 4096]);
      CheckEquals(1, Data[Index * 4096 + 1]);
    end;
    CheckEquals(63, Refs[0][10]);
    CheckEquals(0, Refs[63][10]);
    CheckEquals(63, Refs[64][10]);
    for Index := Low(Refs) to High(Refs) do
      CheckEquals(Format('memo-value-%.3d', [Index]),
        string(DecodeDBParadoxMemoText(ReadDBParadoxMemoValue(Data, Refs[Index]))));
  finally
    Writer.Free;
  end;
end;

procedure TTestDBParadoxMemo.RoundTripsAllocationBoundaryAndLargeBinaryValues;
const
  Sizes: array[0..3] of Integer = (2, 2048, 2049, 9000);
var
  Writer: TDBParadoxMemoWriter;
  Ref, Value, Actual, Data: TBytes;
  Size, Index: Integer;
begin
  for Size in Sizes do
  begin
    Writer := TDBParadoxMemoWriter.Create(NewDBParadoxMemoImage(0), 0);
    try
      SetLength(Value, Size);
      for Index := 0 to High(Value) do
        Value[Index] := Byte(Index mod 256);
      Ref := Writer.EncodeBinary(Value, 12, 'Payload');
      Data := Writer.CopyMemoFile;
      Actual := ReadDBParadoxMemoValue(Data, Ref);
      CheckEquals(Size, Length(Actual));
      CheckTrue(CompareMem(@Value[0], @Actual[0], Size));
      if Size = 2 then
        CheckEquals(4096, Length(Data))
      else if Size = 2048 then
        CheckEquals(3, Data[4096])
      else
        CheckEquals(2, Data[4096]);
    finally
      Writer.Free;
    end;
  end;
end;

procedure TTestDBParadoxMemo.RejectsInvalidReferences;
var
  Writer: TDBParadoxMemoWriter;
  Ref, Data: TBytes;

  procedure CheckRejected(const Image: TBytes);
  begin
    try
      ReadDBParadoxMemoValue(Image, Ref);
      Fail('Expected malformed memo reference to be rejected');
    except
      on E: EDBParadoxMemoError do ;
    end;
  end;

begin
  Writer := TDBParadoxMemoWriter.Create(NewDBParadoxMemoImage(0), 0);
  try
    Ref := Writer.EncodeText('external memo', 10, 'Note');
    CheckRejected(nil);
    Data := Writer.CopyMemoFile;
    CheckRejected(Copy(Data, 0, Length(Data) - 1));
    Ref[0] := 64;
    CheckRejected(Data);
    Ref[0] := 63;
    Data[4096 + 12 + 63 * 5] := 255;
    Ref[4] := 17;
    Data[4096 + 12 + 63 * 5 + 1] := 2;
    Data[4096 + 12 + 63 * 5 + 4] := 1;
    CheckRejected(Data);
  finally
    Writer.Free;
  end;
end;

initialization
  RegisterTest(TTestDBParadoxMemo);
end.
