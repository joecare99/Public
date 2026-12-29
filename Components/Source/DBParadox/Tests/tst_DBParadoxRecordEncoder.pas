unit tst_DBParadoxRecordEncoder;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestDBParadoxRecordEncoder = class(TTestCase)
  published
    procedure MatchesCrossImplementationGoldenVector;
    procedure EncodesWindows1252AlphaAndZeroPadding;
    procedure EncodesExplicitAlphaCodePagesLosslessly;
    procedure RejectsUnrepresentableExplicitAlphaText;
    procedure EncodesParadoxShortLongAndAutoIncrement;
    procedure EncodesSignedParadoxLongValuesAndZero;
    procedure EncodesNullAndEmptyValuesAsZeroes;
    procedure RejectsInvalidIntegerAndFieldWidth;
    procedure RejectsUnrepresentableParadoxLongMinimum;
    procedure RejectsNonEmptyMemoAndUnsupportedTypes;
    procedure EncodesParadoxNumberAndDate;
    procedure EncodesNullNumberAndDateAsZeroes;
    procedure RejectsMalformedNumberAndDateWidths;
    procedure RejectsMismatchedValueCount;
  end;

implementation

uses
  SysUtils, DBParadoxConformanceVectors, DBParadoxRecordEncoder, DBParadoxMemo;

procedure TTestDBParadoxRecordEncoder.EncodesExplicitAlphaCodePagesLosslessly;
const
  Pages: array[0..2] of Word = (437, 850, 1252);
  CentBytes: array[0..2] of Byte = ($9B, $BD, $A2);
var
  Fields: TDBParadoxRecordFields;
  Encoded, Input: TBytes;
  Text: UnicodeString;
  PageIndex, ByteValue: Integer;
begin
  SetLength(Fields, 1);
  Fields[0].Name := 'Label';
  Fields[0].TypeCode := $01;
  Fields[0].Length := 2;
  for PageIndex := Low(Pages) to High(Pages) do
  begin
    Encoded := EncodeDBParadoxRecord(Fields, [WideChar($00A2)], nil,
      Pages[PageIndex]);
    CheckEquals(CentBytes[PageIndex], Encoded[0]);
    CheckEquals(0, Encoded[1]);
    for ByteValue := 1 to 255 do
    begin
      Input := [Byte(ByteValue)];
      Text := DecodeDBParadoxMemoTextCodePage(Input, Pages[PageIndex]);
      if Text = WideChar($FFFF) then Continue;
      Encoded := EncodeDBParadoxRecord(Fields, [Text], nil, Pages[PageIndex]);
      SetLength(Encoded, 1);
      CheckTrue(DecodeDBParadoxMemoTextCodePage(Encoded, Pages[PageIndex]) = Text);
    end;
  end;
end;

procedure TTestDBParadoxRecordEncoder.RejectsUnrepresentableExplicitAlphaText;
var
  Fields: TDBParadoxRecordFields;

  procedure CheckRejected(const Text: UnicodeString; CodePage: Word);
  begin
    try
      EncodeDBParadoxRecord(Fields, [Text], nil, CodePage);
      Fail('Expected strict alpha encoding to reject the value.');
    except
      on E: EDBParadoxRecordEncodingError do ;
    end;
  end;

begin
  SetLength(Fields, 1);
  Fields[0].Name := 'Label';
  Fields[0].TypeCode := $01;
  Fields[0].Length := 4;
  CheckRejected(WideChar($20AC), 850);
  CheckRejected(WideChar($4E2D), 1252);
  CheckRejected(WideChar($FFFF), 1252);
  CheckRejected('A' + WideChar(0) + 'B', 850);
  CheckRejected(WideChar($D83D) + WideChar($DE00), 850);
  CheckRejected('ABCDE', 850);
  CheckRejected('A', 999);
end;

procedure TTestDBParadoxRecordEncoder.MatchesCrossImplementationGoldenVector;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
  Encoded: TBytes;
  Expected: TBytes;
begin
  Fields := nil;
  SetLength(Fields, 4);
  Fields[0].Name := 'Label';
  Fields[0].TypeCode := $01;
  Fields[0].Length := 7;
  Fields[1].Name := 'Small';
  Fields[1].TypeCode := $03;
  Fields[1].Length := 2;
  Fields[2].Name := 'Large';
  Fields[2].TypeCode := $04;
  Fields[2].Length := 4;
  Fields[3].Name := 'Auto';
  Fields[3].TypeCode := $16;
  Fields[3].Length := 4;
  Values := ['Ä€漢', '32767', '91041', '91042'];
  Expected := DecodeDBParadoxHex(ReadDBParadoxVector('record-mixed-types'));

  Encoded := EncodeDBParadoxRecord(Fields, Values);

  CheckEquals(Length(Expected), Length(Encoded));
  CheckEquals(0, CompareByte(Encoded[0], Expected[0], Length(Expected)));
end;

procedure TTestDBParadoxRecordEncoder.EncodesWindows1252AlphaAndZeroPadding;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
  Encoded: TBytes;
begin
  Fields := nil;
  SetLength(Fields, 1);
  Fields[0].Name := 'Label';
  Fields[0].TypeCode := $01;
  Fields[0].Length := 7;
  Values := ['Ä€漢'];

  Encoded := EncodeDBParadoxRecord(Fields, Values);

  CheckEquals(7, Length(Encoded));
  CheckEquals($C4, Encoded[0]);
  CheckEquals($80, Encoded[1]);
  CheckEquals(Ord('?'), Encoded[2]);
  CheckEquals(0, Encoded[3]);
  CheckEquals(0, Encoded[6]);
end;

procedure TTestDBParadoxRecordEncoder.EncodesParadoxShortLongAndAutoIncrement;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
  Encoded: TBytes;
begin
  Fields := nil;
  SetLength(Fields, 3);
  Fields[0].Name := 'Small';
  Fields[0].TypeCode := $03;
  Fields[0].Length := 2;
  Fields[1].Name := 'Large';
  Fields[1].TypeCode := $04;
  Fields[1].Length := 4;
  Fields[2].Name := 'Auto';
  Fields[2].TypeCode := $16;
  Fields[2].Length := 4;
  Values := ['32767', '91041', '91042'];

  Encoded := EncodeDBParadoxRecord(Fields, Values);

  CheckEquals($FF, Encoded[0]);
  CheckEquals($FF, Encoded[1]);
  CheckEquals($80, Encoded[2]);
  CheckEquals($01, Encoded[3]);
  CheckEquals($63, Encoded[4]);
  CheckEquals($A1, Encoded[5]);
  CheckEquals($80, Encoded[6]);
  CheckEquals($01, Encoded[7]);
  CheckEquals($63, Encoded[8]);
  CheckEquals($A2, Encoded[9]);
end;

procedure TTestDBParadoxRecordEncoder.
  EncodesSignedParadoxLongValuesAndZero;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
  Encoded: TBytes;
begin
  Fields := nil;
  SetLength(Fields, 1);
  Fields[0].Name := 'Value';
  Fields[0].TypeCode := $04;
  Fields[0].Length := 4;

  Values := ['0'];
  Encoded := EncodeDBParadoxRecord(Fields, Values);
  CheckEquals($80, Encoded[0]);
  CheckEquals(0, Encoded[1]);
  CheckEquals(0, Encoded[2]);
  CheckEquals(0, Encoded[3]);

  Values := ['-1'];
  Encoded := EncodeDBParadoxRecord(Fields, Values);
  CheckEquals($7F, Encoded[0]);
  CheckEquals($FF, Encoded[1]);
  CheckEquals($FF, Encoded[2]);
  CheckEquals($FF, Encoded[3]);

  Values := ['-2147483647'];
  Encoded := EncodeDBParadoxRecord(Fields, Values);
  CheckEquals(0, Encoded[0]);
  CheckEquals(0, Encoded[1]);
  CheckEquals(0, Encoded[2]);
  CheckEquals(1, Encoded[3]);

  Values := ['2147483647'];
  Encoded := EncodeDBParadoxRecord(Fields, Values);
  CheckEquals($FF, Encoded[0]);
  CheckEquals($FF, Encoded[1]);
  CheckEquals($FF, Encoded[2]);
  CheckEquals($FF, Encoded[3]);
end;

procedure TTestDBParadoxRecordEncoder.EncodesNullAndEmptyValuesAsZeroes;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
  Encoded: TBytes;
  Index: SizeInt;
begin
  Fields := nil;
  SetLength(Fields, 3);
  Fields[0].Name := 'Text';
  Fields[0].TypeCode := $01;
  Fields[0].Length := 3;
  Fields[1].Name := 'Integer';
  Fields[1].TypeCode := $04;
  Fields[1].Length := 4;
  Fields[2].Name := 'Memo';
  Fields[2].TypeCode := $0C;
  Fields[2].Length := 4;
  Values := ['', '', ''];

  Encoded := EncodeDBParadoxRecord(Fields, Values);

  for Index := 0 to High(Encoded) do
    CheckEquals(0, Encoded[Index]);
end;

procedure TTestDBParadoxRecordEncoder.RejectsInvalidIntegerAndFieldWidth;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
begin
  Fields := nil;
  SetLength(Fields, 1);
  Fields[0].Name := 'ID';
  Fields[0].TypeCode := $04;
  Fields[0].Length := 4;
  Values := ['2147483648'];
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected an out-of-range integer to be rejected.');
  except
    on E: EDBParadoxRecordEncodingError do ;
  end;

  Fields[0].Length := 3;
  Values := ['1'];
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected a malformed integer field width to be rejected.');
  except
    on E: EDBParadoxRecordEncodingError do ;
  end;
end;

procedure TTestDBParadoxRecordEncoder.
  RejectsUnrepresentableParadoxLongMinimum;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
begin
  Fields := nil;
  SetLength(Fields, 1);
  Fields[0].Name := 'Value';
  Fields[0].TypeCode := $04;
  Fields[0].Length := 4;
  Values := ['-2147483648'];
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected the null-colliding Long minimum to be rejected.');
  except
    on E: EDBParadoxRecordEncodingError do ;
  end;
end;

procedure TTestDBParadoxRecordEncoder.RejectsNonEmptyMemoAndUnsupportedTypes;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
begin
  Fields := nil;
  SetLength(Fields, 1);
  Fields[0].Name := 'Memo';
  Fields[0].TypeCode := $0C;
  Fields[0].Length := 4;
  Values := ['not empty'];
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected non-empty memo content to be rejected.');
  except
    on E: EDBParadoxUnsupportedRecordField do ;
  end;

  Values := [' '];
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected whitespace-only memo content to be rejected.');
  except
    on E: EDBParadoxUnsupportedRecordField do ;
  end;

  Fields[0].Name := 'Date';
  Fields[0].TypeCode := $05;
  Fields[0].Length := 4;
  Values := [''];
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected an unsupported field type to be rejected.');
  except
    on E: EDBParadoxUnsupportedRecordField do ;
  end;
end;

procedure TTestDBParadoxRecordEncoder.EncodesParadoxNumberAndDate;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
  Encoded: TBytes;
begin
  Fields := nil;
  SetLength(Fields, 2);
  Fields[0].Name := 'Number';
  Fields[0].TypeCode := $06;
  Fields[0].Length := 8;
  Fields[1].Name := 'Purchased';
  Fields[1].TypeCode := $02;
  Fields[1].Length := 4;
  { 8.0 als Double und TDateTime 34851 (Tage seit 1899-12-30). }
  Values := ['8', '34851'];

  Encoded := EncodeDBParadoxRecord(Fields, Values);

  CheckEquals(12, Length(Encoded));
  { 8.0 = 0x4020000000000000, Vorzeichenbit gekippt, big-endian. }
  CheckEquals($C0, Encoded[0]);
  CheckEquals($20, Encoded[1]);
  CheckEquals(0, Encoded[2]);
  CheckEquals(0, Encoded[7]);
  { 34851 + 693594 = 728445 = 0x000B1D7D, gekippt, big-endian. }
  CheckEquals($80, Encoded[8]);
  CheckEquals($0B, Encoded[9]);
  CheckEquals($1D, Encoded[10]);
  CheckEquals($7D, Encoded[11]);
end;

procedure TTestDBParadoxRecordEncoder.EncodesNullNumberAndDateAsZeroes;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
  Encoded: TBytes;
  Index: SizeInt;
begin
  Fields := nil;
  SetLength(Fields, 2);
  Fields[0].Name := 'Number';
  Fields[0].TypeCode := $06;
  Fields[0].Length := 8;
  Fields[1].Name := 'Purchased';
  Fields[1].TypeCode := $02;
  Fields[1].Length := 4;
  Values := ['', ''];

  Encoded := EncodeDBParadoxRecord(Fields, Values);

  for Index := 0 to High(Encoded) do
    CheckEquals(0, Encoded[Index]);
end;

procedure TTestDBParadoxRecordEncoder.RejectsMalformedNumberAndDateWidths;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
begin
  Fields := nil;
  SetLength(Fields, 1);
  Fields[0].Name := 'Number';
  Fields[0].TypeCode := $06;
  Fields[0].Length := 4;
  Values := ['1'];
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected a malformed number field width to be rejected.');
  except
    on E: EDBParadoxRecordEncodingError do ;
  end;

  Fields[0].Name := 'Purchased';
  Fields[0].TypeCode := $02;
  Fields[0].Length := 8;
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected a malformed date field width to be rejected.');
  except
    on E: EDBParadoxRecordEncodingError do ;
  end;
end;

procedure TTestDBParadoxRecordEncoder.RejectsMismatchedValueCount;
var
  Fields: TDBParadoxRecordFields;
  Values: TDBParadoxRecordValues;
begin
  Fields := nil;
  SetLength(Fields, 1);
  Fields[0].Name := 'ID';
  Fields[0].TypeCode := $04;
  Fields[0].Length := 4;
  Values := [];
  try
    EncodeDBParadoxRecord(Fields, Values);
    Fail('Expected a value-count mismatch to be rejected.');
  except
    on E: EDBParadoxRecordEncodingError do ;
  end;
end;

initialization
  RegisterTest(TTestDBParadoxRecordEncoder);

end.
