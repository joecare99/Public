unit tst_AHW52_GenealogyNumberFormattingTests;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry;

type
  TTestAHW52GenealogyNumberFormatting = class(TTestCase)
  private
    FOriginalSettings: TFormatSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestInteger;
    procedure TestZero;
    procedure TestDecimal;
    procedure TestNegative;
    procedure TestMultiDigitDecimal;
  end;

implementation

uses
  GenealogyNumberFormatting;

procedure TTestAHW52GenealogyNumberFormatting.SetUp;
begin
  inherited SetUp;
  FOriginalSettings := DefaultFormatSettings;
  DefaultFormatSettings.DecimalSeparator := ',';
end;

procedure TTestAHW52GenealogyNumberFormatting.TearDown;
begin
  DefaultFormatSettings := FOriginalSettings;
  inherited TearDown;
end;

procedure TTestAHW52GenealogyNumberFormatting.TestInteger;
begin
  AssertEquals(StringOfChar(' ', 23) + '42',
    FormatGenealogyNumber25(42));
end;

procedure TTestAHW52GenealogyNumberFormatting.TestZero;
begin
  AssertEquals(StringOfChar(' ', 24) + '0',
    FormatGenealogyNumber25(0));
end;

procedure TTestAHW52GenealogyNumberFormatting.TestDecimal;
begin
  AssertEquals(StringOfChar(' ', 22) + '1,5',
    FormatGenealogyNumber25(1.5));
end;

procedure TTestAHW52GenealogyNumberFormatting.TestNegative;
begin
  AssertEquals(StringOfChar(' ', 20) + '-2,25',
    FormatGenealogyNumber25(-2.25));
end;

procedure TTestAHW52GenealogyNumberFormatting.TestMultiDigitDecimal;
begin
  AssertEquals(StringOfChar(' ', 18) + '123,456',
    FormatGenealogyNumber25(123.456));
end;

initialization
  RegisterTest(TTestAHW52GenealogyNumberFormatting);

end.
