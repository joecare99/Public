unit tst_AHW52_IndexBoundaryTests;

{$mode objfpc}{$H+}

interface

uses fpcunit, testregistry;

type
  TTestAHW52IndexBoundary = class(TTestCase)
  published
    procedure SingleBlockBoundariesAndMismatches;
    procedure UnsupportedLayoutsAndTruncationAreRefused;
    procedure EncryptedSingleBlocksAreRead;
  end;

implementation

uses SysUtils, DBParadoxBlockCipher, AHW52IndexBoundaryComparison;

procedure Put16(var Data: TBytes; Offset, Value: Integer);
begin
  Data[Offset] := Value and $FF;
  Data[Offset + 1] := (Value shr 8) and $FF;
end;

procedure BuildPair(out Xg, Yg: TBytes);
var
  I: Integer;
begin
  Xg := nil;
  Yg := nil;
  SetLength(Xg, 3072);
  SetLength(Yg, 3072);
  Put16(Xg, 0, 10); Put16(Yg, 0, 14);
  Put16(Xg, 2, 2048); Put16(Yg, 2, 2048);
  Xg[4] := 8; Yg[4] := 7; Xg[5] := 1; Yg[5] := 1;
  Xg[6] := 2; Yg[6] := 1;
  for I := 0 to 3 do
  begin
    Put16(Xg, $0A + 2 * I, 1);
    Put16(Yg, $0A + 2 * I, 1);
  end;
  Put16(Yg, $1E, 1); Yg[$20] := 1;
  Put16(Xg, $21, 3); Put16(Xg, $23, 2); Put16(Yg, $21, 2);
  Xg[$78] := 4; Xg[$79] := 4; Xg[$7A] := $16; Xg[$7B] := 4;
  Xg[$7C] := 3; Xg[$7D] := 2;
  Move(Xg[$78], Yg[$58], 4);
  Put16(Xg, 2048 + 4, 10);
  for I := 0 to 7 do
  begin
    Xg[2054 + I] := I + 1;
    Xg[2064 + I] := I + 11;
    Yg[2054 + I] := I + 1;
  end;
  Yg[2062] := $80; Yg[2063] := 1;
  Yg[2064] := $80; Yg[2065] := 2;
  Yg[2066] := $80;
end;

procedure TTestAHW52IndexBoundary.SingleBlockBoundariesAndMismatches;
var
  Xg, Yg: TBytes;
  O: TIndexBoundaryObservation;
begin
  BuildPair(Xg, Yg);
  InspectSingleBlockSecondaryPair(Xg, Yg, O);
  AssertEquals(8, O.KeyWidth);
  AssertEquals(2, O.XgEntries);
  AssertEquals(1, O.YgEntries);
  AssertTrue(O.ReferenceValid and O.CountMatches and O.FirstKeyEqual);
  AssertFalse(O.LastKeyEqual);
  AssertEquals(0, O.ReservedValue);

  Move(Xg[2064], Yg[2054], 8);
  Yg[2063] := 0;
  Yg[2065] := 1;
  Yg[2067] := 1;
  InspectSingleBlockSecondaryPair(Xg, Yg, O);
  AssertFalse('Missing block reference', O.ReferenceValid);
  AssertFalse('Incorrect count', O.CountMatches);
  AssertFalse('Different first boundary', O.FirstKeyEqual);
  AssertTrue('Last boundary', O.LastKeyEqual);
  AssertEquals('Nonzero reserved value is visible', 1, O.ReservedValue);
  Yg[2063] := 2;
  Yg[2054] := 99;
  InspectSingleBlockSecondaryPair(Xg, Yg, O);
  AssertFalse('Out-of-range reference', O.ReferenceValid);
  AssertFalse('Unmatched boundary', O.FirstKeyEqual or O.LastKeyEqual);
end;

procedure TTestAHW52IndexBoundary.UnsupportedLayoutsAndTruncationAreRefused;
var
  Xg, Yg: TBytes;
  O: TIndexBoundaryObservation;
  Refused: Boolean;

  procedure CheckRefusal(const Name: string);
  begin
    Refused := False;
    try
      InspectSingleBlockSecondaryPair(Xg, Yg, O);
    except
      on E: EIndexBoundaryComparison do Refused := True;
    end;
    AssertTrue(Name, Refused);
    AssertEquals('No partial results', 0, O.XgEntries);
  end;

begin
  BuildPair(Xg, Yg); SetLength(Yg, Length(Yg) - 1);
  CheckRefusal('Truncated file');
  BuildPair(Xg, Yg); Yg[$20] := 2;
  CheckRefusal('Multiple levels');
  BuildPair(Xg, Yg); Put16(Yg, $0C, 2);
  CheckRefusal('Multiple blocks');
  BuildPair(Xg, Yg); Yg[$59] := 3;
  CheckRefusal('Mismatched descriptor');
  BuildPair(Xg, Yg); Put16(Yg, 2052, 14); Yg[6] := 2;
  Move(Yg[2054], Yg[2068], 14);
  CheckRefusal('Multiple entries, including possible duplicate references');
  BuildPair(Xg, Yg); Put16(Xg, 2052, $FFFF);
  CheckRefusal('Invalid occupancy');
  BuildPair(Xg, Yg); Yg[2062] := 0;
  CheckRefusal('Invalid reference encoding');
  BuildPair(Xg, Yg);
  Move(Yg[2048], Yg[$5C], 1024);
  SetLength(Yg, $5C + 1024);
  Put16(Yg, 2, $5C);
  Yg[$25] := 0; Yg[$26] := $FF; Yg[$27] := 0; Yg[$28] := $FF;
  CheckRefusal('Truncated encryption header');
end;

procedure TTestAHW52IndexBoundary.EncryptedSingleBlocksAreRead;
var
  Xg, Yg, Block: TBytes;
  O: TIndexBoundaryObservation;
begin
  BuildPair(Xg, Yg);
  Xg[$25] := $78; Xg[$26] := $56; Xg[$27] := $34; Xg[$28] := $12;
  Yg[$25] := $78; Yg[$26] := $56; Yg[$27] := $34; Yg[$28] := $12;
  Block := Copy(Xg, 2048, 1024);
  TBlockCipher.EncryptDatabaseBlock(Block, $12345678, 1);
  Move(Block[0], Xg[2048], 1024);
  Block := Copy(Yg, 2048, 1024);
  TBlockCipher.EncryptDatabaseBlock(Block, $12345678, 1);
  Move(Block[0], Yg[2048], 1024);
  InspectSingleBlockSecondaryPair(Xg, Yg, O);
  AssertTrue(O.ReferenceValid and O.CountMatches and O.FirstKeyEqual);
  AssertFalse(O.LastKeyEqual);
end;

initialization
  RegisterTest(TTestAHW52IndexBoundary);

end.
