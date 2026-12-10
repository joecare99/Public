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
    procedure ReturnedComparatorOutlivesFactory;
  end;

implementation

uses
  SysUtils, DBParadoxComparator;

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

initialization
  RegisterTest(TTestDBParadoxComparator);
end.
