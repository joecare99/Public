unit TestHelpers;

interface

uses
  TestFramework, SysUtils, AHNHelpers, AHNGlobals;

type
  THelperTests = class(TTestCase)
  published
    procedure TestZahl6Klein;
    procedure TestZahl6Null;
    procedure TestZahl6Lang;
    procedure TestJahrFilterText;
    procedure TestDatumUnit1Leer;
    procedure TestDatumUnit1HK;
    procedure TestDatumUnit1Normal;
    procedure TestDatumUnit19Leer;
    procedure TestDatumUnit19HK;
    procedure TestUmlautObercase;
  end;

implementation

procedure THelperTests.TestZahl6Klein;
begin
  CheckEquals('000042', AHNHelpers.Zahl6(42));
end;

procedure THelperTests.TestZahl6Null;
begin
  CheckEquals('000000', AHNHelpers.Zahl6(0));
end;

procedure THelperTests.TestZahl6Lang;
begin
  { Sieben Ziffern werden links abgeschnitten. }
  CheckEquals('234567', AHNHelpers.Zahl6(1234567));
end;

procedure THelperTests.TestJahrFilterText;
begin
  CheckEquals('gebjahr<=1950 and taufjahr<=1950', jahrFilterText(1950));
end;

procedure THelperTests.TestDatumUnit1Leer;
begin
  CheckEquals('', AHNHelpers.DatumNormalisiertUnit1('..'));
end;

procedure THelperTests.TestDatumUnit1HK;
var
  s: AnsiString;
begin
  s := 'HK 12.1990';
  CheckEquals('HK 12.1990', AHNHelpers.DatumNormalisiertUnit1(s));
end;

procedure THelperTests.TestDatumUnit1Normal;
begin
  CheckEquals('01.02.1990', AHNHelpers.DatumNormalisiertUnit1('01.02.1990'));
end;

procedure THelperTests.TestDatumUnit19Leer;
begin
  CheckEquals('', AHNHelpers.DatumNormalisiertUnit19('..'));
end;

procedure THelperTests.TestDatumUnit19HK;
var
  s: AnsiString;
begin
  s := 'HK 12.1990';
  CheckEquals('HK 12.1990', AHNHelpers.DatumNormalisiertUnit19(s));
end;

procedure THelperTests.TestUmlautObercase;
begin
  CheckEquals('M' + #$C4 + 'LLER', AHNHelpers.UmlautObercase('m' + #$E4 + 'ller'));
end;

initialization
  RegisterTest(THelperTests.Suite);
end.
