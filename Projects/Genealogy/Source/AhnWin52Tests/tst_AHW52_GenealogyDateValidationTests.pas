unit tst_AHW52_GenealogyDateValidationTests;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry;

type
  TTestAHW52GenealogyDateValidation = class(TTestCase)
  private
    FOriginalSettings: TFormatSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestAllPartsEmpty;
    procedure TestWhitespacePartsAreEmpty;
    procedure TestValidDate;
    procedure TestPartiallyFilledDate;
    procedure TestInvalidMonth;
    procedure TestInvalidDay;
    procedure TestLeapYearDate;
    procedure TestNonLeapCenturyDate;
    procedure TestYearOnly;
  end;

implementation

uses
  GenealogyDateValidation;

procedure TTestAHW52GenealogyDateValidation.SetUp;
begin
  inherited SetUp;
  FOriginalSettings := DefaultFormatSettings;
  DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
  DefaultFormatSettings.DateSeparator := '.';
end;

procedure TTestAHW52GenealogyDateValidation.TearDown;
begin
  DefaultFormatSettings := FOriginalSettings;
  inherited TearDown;
end;

procedure TTestAHW52GenealogyDateValidation.TestAllPartsEmpty;
begin
  AssertEquals('', BuildGenealogyDateValidationMessage('', '', ''));
end;

procedure TTestAHW52GenealogyDateValidation.TestWhitespacePartsAreEmpty;
begin
  AssertEquals('', BuildGenealogyDateValidationMessage(' ', '  ', '   '));
end;

procedure TTestAHW52GenealogyDateValidation.TestValidDate;
begin
  AssertEquals('', BuildGenealogyDateValidationMessage('01', '02', '1990'));
end;

procedure TTestAHW52GenealogyDateValidation.TestPartiallyFilledDate;
begin
  AssertEquals('Datum : 01..1990   Okay ?',
    BuildGenealogyDateValidationMessage('01', '', '1990'));
end;

procedure TTestAHW52GenealogyDateValidation.TestInvalidMonth;
begin
  AssertEquals('Datum : 01.13.1990   Okay ?',
    BuildGenealogyDateValidationMessage('01', '13', '1990'));
end;

procedure TTestAHW52GenealogyDateValidation.TestInvalidDay;
begin
  AssertEquals('Datum : 31.02.1990   Okay ?',
    BuildGenealogyDateValidationMessage('31', '02', '1990'));
end;

procedure TTestAHW52GenealogyDateValidation.TestLeapYearDate;
begin
  AssertEquals('', BuildGenealogyDateValidationMessage('29', '02', '2000'));
end;

procedure TTestAHW52GenealogyDateValidation.TestNonLeapCenturyDate;
begin
  AssertEquals('Datum : 29.02.1900   Okay ?',
    BuildGenealogyDateValidationMessage('29', '02', '1900'));
end;

procedure TTestAHW52GenealogyDateValidation.TestYearOnly;
begin
  AssertEquals('Datum : ..1990   Okay ?',
    BuildGenealogyDateValidationMessage('', '', '1990'));
end;

initialization
  RegisterTest(TTestAHW52GenealogyDateValidation);

end.
