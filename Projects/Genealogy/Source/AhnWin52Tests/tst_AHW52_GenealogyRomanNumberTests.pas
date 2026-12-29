unit tst_AHW52_GenealogyRomanNumberTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52GenealogyRomanNumber = class(TTestCase)
  published
    procedure TestDelphiReferenceValues;
    procedure TestOutOfRangeKeepsPreviousResult;
  end;

implementation

uses
  GenealogyRomanNumber;

procedure TTestAHW52GenealogyRomanNumber.TestDelphiReferenceValues;
var
  value: string;
begin
  value := '';
  FormatGenealogyRomanNumber(0, value);
  AssertEquals(' ', value);
  FormatGenealogyRomanNumber(4, value);
  AssertEquals('IV', value);
  FormatGenealogyRomanNumber(39, value);
  AssertEquals('XXXIX', value);
  FormatGenealogyRomanNumber(49, value);
  AssertEquals('IL', value);
  FormatGenealogyRomanNumber(60, value);
  AssertEquals('LX', value);
end;

procedure TTestAHW52GenealogyRomanNumber.TestOutOfRangeKeepsPreviousResult;
var
  value: string;
begin
  value := 'unchanged';
  FormatGenealogyRomanNumber(61, value);
  AssertEquals('unchanged', value);
  FormatGenealogyRomanNumber(-1, value);
  AssertEquals('unchanged', value);
end;

initialization
  RegisterTest(TTestAHW52GenealogyRomanNumber);

end.
