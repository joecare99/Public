unit tst_AHW52_GenealogyAgeTextTests;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, fpcunit, testregistry;

type
  TTestAHW52GenealogyAgeText = class(TTestCase)
  private
    FOriginalSettings: TFormatSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestApproximateAgeWhenDeathMonthIsMissing;
    procedure TestExactAge;
    procedure TestBaptismDateReturnsYearsOnly;
  end;

implementation

uses
  GenealogyAgeText;

procedure TTestAHW52GenealogyAgeText.SetUp;
begin
  inherited SetUp;
  FOriginalSettings := DefaultFormatSettings;
  DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
  DefaultFormatSettings.DateSeparator := '.';
end;

procedure TTestAHW52GenealogyAgeText.TearDown;
begin
  DefaultFormatSettings := FOriginalSettings;
  inherited TearDown;
end;

procedure TTestAHW52GenealogyAgeText.TestApproximateAgeWhenDeathMonthIsMissing;
begin
  AssertEquals('ca. 98 J', BuildGenealogyAgeText(
    '21', '01', '1971', '2069', '', '03', '', '', ''));
end;

procedure TTestAHW52GenealogyAgeText.TestExactAge;
begin
  AssertEquals('13 T1 M 98 J ', BuildGenealogyAgeText(
    '21', '01', '1971', '2069', '03', '03', '', '', ''));
end;

procedure TTestAHW52GenealogyAgeText.TestBaptismDateReturnsYearsOnly;
begin
  AssertEquals('98 J ', BuildGenealogyAgeText(
    '', '', '', '2069', '03', '03', '1971', '01', '21'));
end;

initialization
  RegisterTest(TTestAHW52GenealogyAgeText);

end.
