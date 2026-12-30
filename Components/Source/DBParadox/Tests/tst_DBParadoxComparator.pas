unit tst_DBParadoxComparator;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestDBParadoxComparator = class(TTestCase)
  published
    procedure ResolvesIndependentlyRegisteredComparators;
    procedure RejectsMissingAndDuplicateRegistrations;
    procedure SortOrderSelectsRegisteredComparator;
    procedure ReturnedComparatorOutlivesFactory;
    procedure Intl850MatchesSyntheticBdeExamples;
    procedure Intl850RejectsUnsupportedInputs;
    procedure Intl850ComparesTypedCompositeKeys;
    procedure CompositeKeysRejectInvalidShapes;
    procedure IntlDriversRegisterWithSeparateEncodings;
    procedure IntlDriversRejectUnsupportedInputs;
    procedure DBWinUS0MatchesSyntheticBdeExamples;
    procedure DBWinUS0RejectsUnsupportedInputs;
    procedure AsciiMatchesDBWinUS0WithCP437;
    procedure AsciiRejectsUnsupportedInputs;
  end;

implementation

uses
  SysUtils, DBParadoxComparator, DBParadoxIntl850Comparator,
  DBParadoxSecondaryKeyComparator,
  DBParadoxIntlDriversComparator, DBParadoxDBWinUS0Comparator,
  DBParadoxAsciiComparator;


type
  TTestComparator = class(TInterfacedObject, IComparator)
  private
    FName: string;
    FEncoding: Word;
    FReverse: Boolean;
    FLastLeft: RawByteString;
    FLastCaseInsensitive: Boolean;
  public
    constructor Create(const AName: string; AEncoding: Word;
      AReverse: Boolean);
    function Compare(const ALeft, ARight: RawByteString;
      ACaseInsensitive: Boolean): ShortInt;
    function GetEncoding: Word;
    function GetCompName: string;
  end;

constructor TTestComparator.Create(const AName: string; AEncoding: Word;
  AReverse: Boolean);
begin
  inherited Create;
  FName := AName;
  FEncoding := AEncoding;
  FReverse := AReverse;
end;

function TTestComparator.Compare(const ALeft, ARight: RawByteString;
  ACaseInsensitive: Boolean): ShortInt;
var
  L, R: RawByteString;
  V: Integer;
begin
  FLastLeft := ALeft;
  FLastCaseInsensitive := ACaseInsensitive;
  L := ALeft;
  R := ARight;
  if ACaseInsensitive then
  begin
    L := UpperCase(L);
    R := UpperCase(R);
  end;
  V := CompareStr(L, R);
  if V < 0 then Result := -1
  else if V > 0 then Result := 1
  else Result := 0;
  if FReverse then Result := -Result;
end;

function TTestComparator.GetEncoding: Word;
begin
  Result := FEncoding;
end;

function TTestComparator.GetCompName: string;
begin
  Result := FName;
end;

procedure TTestDBParadoxComparator.ResolvesIndependentlyRegisteredComparators;
var
  Factory: TDBParadoxComparatorFactory;
  Comparator: IComparator;
  First: TTestComparator;
begin
  Factory := TDBParadoxComparatorFactory.Create;
  try
    First := TTestComparator.Create('first', 850, False);
    Factory.RegisterComparator(First);
    Factory.RegisterComparator(TTestComparator.Create('second', 1252, True));
    Comparator := Factory.GetComparator('first');
    CheckEquals(850, Comparator.GetEncoding);
    CheckEquals(-1, Comparator.Compare('a', 'b', False));
    CheckEquals(0, Comparator.Compare('a', 'A', True));
    CheckTrue(Comparator.Compare('a', 'A', False) <> 0);
    Comparator.Compare(RawByteString(#$BD), RawByteString(#$BD), True);
    CheckEquals(1, Length(First.FLastLeft));
    CheckEquals($BD, Ord(First.FLastLeft[1]));
    CheckTrue(First.FLastCaseInsensitive);
    Comparator := Factory.GetComparator('second');
    CheckEquals(1252, Comparator.GetEncoding);
    CheckEquals(1, Comparator.Compare('a', 'b', False));
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxComparator.RejectsMissingAndDuplicateRegistrations;
var
  Factory: TDBParadoxComparatorFactory;
  Rejected: Boolean;
begin
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparator(TTestComparator.Create('known', 850, False));
    Rejected := False;
    try
      Factory.RegisterComparator(TTestComparator.Create('known', 1252, True));
    except
      on E: EDBParadoxComparatorError do Rejected := True;
    end;
    CheckTrue(Rejected, 'A duplicate registration must be rejected.');
    CheckEquals(850, Factory.GetComparator('known').GetEncoding);

    Rejected := False;
    try
      Factory.GetComparator('KNOWN');
    except
      on E: EDBParadoxComparatorNotFound do Rejected := True;
    end;
    CheckTrue(Rejected, 'Unknown or mis-cased names must be rejected.');

    Rejected := False;
    try
      Factory.RegisterComparator(nil);
    except
      on E: EDBParadoxComparatorError do Rejected := True;
    end;
    CheckTrue(Rejected, 'A nil comparator must be rejected.');

    Rejected := False;
    try
      Factory.RegisterComparator(TTestComparator.Create('invalid', 0, False));
    except
      on E: EDBParadoxComparatorError do Rejected := True;
    end;
    CheckTrue(Rejected, 'An unspecified encoding must be rejected.');
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxComparator.ReturnedComparatorOutlivesFactory;
var
  Factory: TDBParadoxComparatorFactory;
  Comparator: IComparator;
begin
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparator(TTestComparator.Create('known', 850, False));
    Comparator := Factory.GetComparator('known');
  finally
    Factory.Free;
  end;
  CheckEquals(-1, Comparator.Compare('a', 'b', False));
end;

procedure TTestDBParadoxComparator.SortOrderSelectsRegisteredComparator;
var
  Factory: TDBParadoxComparatorFactory;
  Comparator: IComparator;
  Rejected: Boolean;
begin
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparatorForSortOrder('intl850',
      TTestComparator.Create('one', 850, False));
    Factory.RegisterComparatorForSortOrder('ANSIINTL',
      TTestComparator.Create('two', 1252, True));
    Comparator := Factory.GetComparatorForSortOrder('INTL850');
    CheckEquals(850, Comparator.GetEncoding);
    CheckEquals(-1, Comparator.Compare('a', 'b', False));
    Comparator := Factory.GetComparatorForSortOrder('ansiintl');
    CheckEquals(1252, Comparator.GetEncoding);
    CheckEquals(1, Comparator.Compare('a', 'b', False));
    Rejected := False;
    try
      Factory.GetComparatorForSortOrder('unknown');
    except
      on E: EDBParadoxComparatorNotFound do Rejected := True;
    end;
    CheckTrue(Rejected, 'Unknown sort orders must not use a fallback.');
    Factory.RegisterComparatorForSortOrder('INTL850',
      TTestComparator.Create('duplicate-case', 850, True));
    Rejected := False;
    try
      Factory.GetComparatorForSortOrder('intl850');
    except
      on E: EDBParadoxComparatorError do Rejected := True;
    end;
    CheckTrue(Rejected, 'Ambiguous sort-order registrations must be rejected.');
  finally
    Factory.Free;
  end;
end;

procedure TTestDBParadoxComparator.Intl850MatchesSyntheticBdeExamples;
var
  Factory: TDBParadoxComparatorFactory;
  Comparator: IComparator;

  procedure CheckPair(const Left, Right: RawByteString;
    Sensitive, Insensitive: ShortInt);
  begin
    CheckEquals(Sensitive, Comparator.Compare(Left, Right, False));
    CheckEquals(-Sensitive, Comparator.Compare(Right, Left, False));
    CheckEquals(Insensitive, Comparator.Compare(Left, Right, True));
    CheckEquals(-Insensitive, Comparator.Compare(Right, Left, True));
  end;

begin
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparator(TDBParadoxIntl850Comparator.Create);
    Comparator := Factory.GetComparator('intl850');
    CheckEquals(850, Comparator.GetEncoding);
    CheckPair('Koblenz', RawByteString('K' + #$94 + 'ln'), -1, -1);
    CheckPair(RawByteString('K' + #$94 + 'ln'), 'Koln', -1, -1);
    CheckPair('Koln', 'Kulmbach', -1, -1);
    CheckPair('a', 'A', -1, 0);
    CheckPair('a', RawByteString(#$A0), -1, -1);
    CheckPair('A', RawByteString(#$A0), 1, -1);
    CheckPair('az', RawByteString(#$A0 + 'a'), 1, 1);
    CheckPair('az', 'Aa', 1, 1);
    CheckPair('oe', RawByteString(#$94), -1, -1);
    CheckPair(RawByteString(#$94), RawByteString(#$99), -1, 0);
    CheckPair('ss', RawByteString(#$E1), -1, -1);
    CheckPair(RawByteString(#$84 + 'x'), 'aex', 1, 1);
    CheckPair(RawByteString(#$E1 + 'x'), 'ssx', 1, 1);
    CheckPair(RawByteString(#$94 + 'x'), 'oex', 1, 1);
    CheckPair(RawByteString(#$91 + 'x'), 'aex', 1, 1);
    CheckPair('', '', 0, 0);
    CheckPair('', ' ', -1, -1);
    CheckPair('a', 'a ', -1, -1);
    CheckPair('a', 'ab', -1, -1);
    CheckPair(RawByteString(StringOfChar(#$84, 255)),
      RawByteString(StringOfChar(#$84, 255)), 0, 0);
    CheckPair(RawByteString(StringOfChar(#$84, 254)),
      RawByteString(StringOfChar(#$84, 255)), -1, -1);
  finally
    Comparator := nil;
    Factory.Free;
  end;
end;

procedure TTestDBParadoxComparator.Intl850ComparesTypedCompositeKeys;
var
  Fields: TDBParadoxSecondaryKeyFields;
  Comparator: TDBParadoxSecondaryKeyComparator;
  Text: IComparator;
  Left, Right: TBytes;
begin
  SetLength(Fields, 3);
  Fields[0].TypeCode := $01; Fields[0].Width := 3;
  Fields[1].TypeCode := $04; Fields[1].Width := 4;
  Fields[2].TypeCode := $01; Fields[2].Width := 2;
  Text := TDBParadoxIntl850Comparator.Create;
  Left := [$61, 0, 0, $80, 0, 0, 2, $7A, 0];
  Right := [$41, 0, 0, $80, 0, 0, 1, $61, 0];
  Comparator := TDBParadoxSecondaryKeyComparator.Create(Fields, Text, True);
  try
    CheckEquals(1, Comparator.Compare(Left, Right));
    CheckEquals(-1, Comparator.Compare(Right, Left));
    Right[6] := 2;
    CheckEquals(1, Comparator.Compare(Left, Right));
    Right[7] := $7A;
    CheckEquals(0, Comparator.Compare(Left, Right));
    Right[0] := $84;
    Left[0] := $61;
    Left[1] := $65;
    CheckEquals(-1, Comparator.Compare(Left, Right));
    CheckEquals(1, Comparator.Compare(Right, Left));
  finally
    Comparator.Free;
  end;
  Left := [$61, 0, 0, $80, 0, 0, 2, $7A, 0];
  Right := [$41, 0, 0, $80, 0, 0, 1, $61, 0];
  Comparator := TDBParadoxSecondaryKeyComparator.Create(Fields, Text, False);
  try
    CheckEquals(-1, Comparator.Compare(Left, Right));
  finally
    Comparator.Free;
  end;
end;

procedure TTestDBParadoxComparator.CompositeKeysRejectInvalidShapes;
var
  Fields: TDBParadoxSecondaryKeyFields;
  Comparator: TDBParadoxSecondaryKeyComparator;
  Text: IComparator;
  Rejected: Boolean;
begin
  SetLength(Fields, 2);
  Fields[0].TypeCode := $01; Fields[0].Width := 3;
  Fields[1].TypeCode := $04; Fields[1].Width := 4;
  Text := TDBParadoxIntl850Comparator.Create;
  Comparator := TDBParadoxSecondaryKeyComparator.Create(Fields, Text, True);
  try
    Rejected := False;
    try
      Comparator.Compare([$61, 0, 0, $80, 0, 0, 1], [$62, 0]);
    except
      on E: EDBParadoxSecondaryKeyError do Rejected := True;
    end;
    CheckTrue(Rejected, 'Truncated keys must be rejected.');
    Rejected := False;
    try
      Comparator.Compare([$61, 0, 0, $80, 0, 0, 1],
        [$62, 0, $63, $80, 0, 0, 1]);
    except
      on E: EDBParadoxSecondaryKeyError do Rejected := True;
    end;
    CheckTrue(Rejected, 'Data after NUL padding must be rejected.');
  finally
    Comparator.Free;
  end;
  Fields[1].Width := 2;
  Rejected := False;
  try
    Comparator := TDBParadoxSecondaryKeyComparator.Create(Fields, Text, True);
    Comparator.Free;
  except
    on E: EDBParadoxSecondaryKeyError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Invalid numeric widths must be rejected.');
end;

procedure TTestDBParadoxComparator.Intl850RejectsUnsupportedInputs;
var
  Comparator: IComparator;
  Rejected: Boolean;
begin
  Comparator := TDBParadoxIntl850Comparator.Create;
  Rejected := False;
  try
    Comparator.Compare(RawByteString('a' + #0 + 'b'), 'a', False);
  except
    on E: EDBParadoxComparatorError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Embedded NUL must not be silently truncated.');
  Rejected := False;
  try
    Comparator.Compare('a', RawByteString('b' + #0), True);
  except
    on E: EDBParadoxComparatorError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Both operands must be validated before comparison.');
  Rejected := False;
  try
    Comparator.Compare(RawByteString(StringOfChar('a', 256)), 'a', False);
  except
    on E: EDBParadoxComparatorError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Input beyond the investigated field size must be rejected.');
end;

procedure TTestDBParadoxComparator.IntlDriversRegisterWithSeparateEncodings;
var
  Factory: TDBParadoxComparatorFactory;
  Intl, AnsiIntl: IComparator;

  procedure CheckPair(const Comparator: IComparator; const Left, Right: RawByteString;
    Sensitive, Insensitive: ShortInt);
  begin
    CheckEquals(Sensitive, Comparator.Compare(Left, Right, False));
    CheckEquals(-Sensitive, Comparator.Compare(Right, Left, False));
    CheckEquals(Insensitive, Comparator.Compare(Left, Right, True));
    CheckEquals(-Insensitive, Comparator.Compare(Right, Left, True));
  end;

begin
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparator(TDBParadoxIntlComparator.Create);
    Factory.RegisterComparator(TDBParadoxAnsiIntlComparator.Create);
    Intl := Factory.GetComparator('intl');
    AnsiIntl := Factory.GetComparator('ANSIINTL');
    CheckEquals(437, Intl.GetEncoding);
    CheckEquals(1252, AnsiIntl.GetEncoding);
    CheckPair(Intl, 'a', 'A', -1, 0);
    CheckPair(AnsiIntl, 'a', 'A', -1, 0);
    CheckPair(Intl, 'Koblenz', RawByteString('K' + #$94 + 'ln'), -1, -1);
    CheckPair(AnsiIntl, 'Koblenz', RawByteString('K' + #$F6 + 'ln'), -1, -1);
    CheckPair(Intl, 'oe', RawByteString(#$94), -1, -1);
    CheckPair(AnsiIntl, 'oe', RawByteString(#$F6), -1, -1);
    CheckPair(Intl, 'ss', RawByteString(#$E1), -1, -1);
    CheckPair(AnsiIntl, 'ss', RawByteString(#$DF), -1, -1);
    CheckPair(Intl, RawByteString(#$86), RawByteString(#$8F), -1, 0);
    CheckPair(Intl, RawByteString(#$91), RawByteString(#$92), -1, 0);
    CheckPair(Intl, RawByteString(#$E8), RawByteString(#$ED), -1, 0);
    CheckPair(Intl, RawByteString(#$E9), RawByteString(#$ED), -1, 1);
    CheckPair(AnsiIntl, RawByteString(#$C5), RawByteString(#$E5), 1, 0);
    CheckPair(AnsiIntl, RawByteString(#$C6), RawByteString(#$E6), 1, 0);
    CheckEquals(0, Intl.Compare('', '', True));
    CheckEquals(0, AnsiIntl.Compare('', '', False));
  finally
    Intl := nil;
    AnsiIntl := nil;
    Factory.Free;
  end;
end;

procedure TTestDBParadoxComparator.IntlDriversRejectUnsupportedInputs;
var
  Comparators: array[0..1] of IComparator;
  I: Integer;
  Rejected: Boolean;
begin
  Comparators[0] := TDBParadoxIntlComparator.Create;
  Comparators[1] := TDBParadoxAnsiIntlComparator.Create;
  for I := Low(Comparators) to High(Comparators) do
  begin
    Rejected := False;
    try
      Comparators[I].Compare(RawByteString('a' + #0 + 'b'), 'a', False);
    except
      on E: EDBParadoxComparatorError do Rejected := True;
    end;
    CheckTrue(Rejected, 'Embedded NUL must be rejected.');
    Rejected := False;
    try
      Comparators[I].Compare(
        RawByteString(StringOfChar('a', 256)), 'a', True);
    except
      on E: EDBParadoxComparatorError do Rejected := True;
    end;
    CheckTrue(Rejected, 'Inputs longer than the tested width must be rejected.');
  end;
end;

procedure TTestDBParadoxComparator.DBWinUS0MatchesSyntheticBdeExamples;
var
  Factory: TDBParadoxComparatorFactory;
  Comparator: IComparator;

  procedure CheckPair(const Left, Right: RawByteString;
    Sensitive, Insensitive: ShortInt);
  begin
    CheckEquals(Sensitive, Comparator.Compare(Left, Right, False));
    CheckEquals(-Sensitive, Comparator.Compare(Right, Left, False));
    CheckEquals(Insensitive, Comparator.Compare(Left, Right, True));
    CheckEquals(-Insensitive, Comparator.Compare(Right, Left, True));
  end;

begin
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparator(TDBParadoxDBWinUS0Comparator.Create);
    Comparator := Factory.GetComparator('DBWINUS0');
    CheckEquals(1252, Comparator.GetEncoding);
    CheckPair('a', 'A', 1, 0);
    CheckPair('a', '[', 1, -1);
    CheckPair('A', '[', -1, -1);
    CheckPair('a', RawByteString(#$E1), -1, -1);
    CheckPair(RawByteString(#$80), RawByteString(#$E9), -1, -1);
    CheckPair('', ' ', -1, -1);
    CheckPair('a', 'a ', -1, -1);
    CheckPair('a', 'ab', -1, -1);
    CheckPair(RawByteString(StringOfChar('x', 255)),
      RawByteString(StringOfChar('x', 255)), 0, 0);
  finally
    Comparator := nil;
    Factory.Free;
  end;
end;

procedure TTestDBParadoxComparator.DBWinUS0RejectsUnsupportedInputs;
var
  Comparator: IComparator;
  Rejected: Boolean;
begin
  Comparator := TDBParadoxDBWinUS0Comparator.Create;
  Rejected := False;
  try
    Comparator.Compare(RawByteString('a' + #0 + 'b'), 'a', False);
  except
    on E: EDBParadoxComparatorError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Embedded NUL must be rejected.');
  Rejected := False;
  try
    Comparator.Compare('a', RawByteString('b' + #0), True);
  except
    on E: EDBParadoxComparatorError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Both operands must be validated before comparison.');
  Rejected := False;
  try
    Comparator.Compare(RawByteString(StringOfChar('a', 256)), 'a', False);
  except
    on E: EDBParadoxComparatorError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Inputs longer than 255 bytes must be rejected.');
end;

procedure TTestDBParadoxComparator.AsciiMatchesDBWinUS0WithCP437;
var
  Factory: TDBParadoxComparatorFactory;
  AsciiComparator, DBWinUS0: IComparator;
begin
  Factory := TDBParadoxComparatorFactory.Create;
  try
    Factory.RegisterComparator(TDBParadoxAsciiComparator.Create);
    AsciiComparator := Factory.GetComparator('ascii');
    DBWinUS0 := TDBParadoxDBWinUS0Comparator.Create;
    CheckEquals(437, AsciiComparator.GetEncoding);
    CheckEquals(1252, DBWinUS0.GetEncoding);
    CheckEquals(DBWinUS0.Compare('a', 'A', False),
      AsciiComparator.Compare('a', 'A', False));
    CheckEquals(0, AsciiComparator.Compare('a', 'A', True));
    CheckEquals(1, AsciiComparator.Compare('a', '[', False));
    CheckEquals(-1, AsciiComparator.Compare('a', '[', True));
    CheckEquals(-1, AsciiComparator.Compare('a', RawByteString(#$E1), False));
    CheckEquals(-1, AsciiComparator.Compare(
      RawByteString(#$80), RawByteString(#$E9), False));
    CheckEquals(-1, AsciiComparator.Compare('a', 'a ', False));
    CheckEquals(0, AsciiComparator.Compare(
      RawByteString(StringOfChar('x', 255)),
      RawByteString(StringOfChar('x', 255)), True));
  finally
    AsciiComparator := nil;
    DBWinUS0 := nil;
    Factory.Free;
  end;
end;

procedure TTestDBParadoxComparator.AsciiRejectsUnsupportedInputs;
var
  Comparator: IComparator;
  Rejected: Boolean;
begin
  Comparator := TDBParadoxAsciiComparator.Create;
  Rejected := False;
  try
    Comparator.Compare(RawByteString('a' + #0 + 'b'), 'a', False);
  except
    on E: EDBParadoxComparatorError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Embedded NUL must be rejected.');
  Rejected := False;
  try
    Comparator.Compare(RawByteString(StringOfChar('a', 256)), 'a', False);
  except
    on E: EDBParadoxComparatorError do Rejected := True;
  end;
  CheckTrue(Rejected, 'Inputs longer than 255 bytes must be rejected.');
end;

initialization
  RegisterTest(TTestDBParadoxComparator);
end.
