unit tst_AHW52_DateWeekdayAbbreviationTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52DateWeekdayAbbreviation = class(TTestCase)
  published
    procedure TestGermanAbbreviationForEachWeekday;
    procedure TestInvalidDateReturnsEmpty;
    procedure TestParsingUsesRegionalShortDateFormat;
    procedure TestDelphiReferenceCenturyAndLeapDates;
    procedure TestDelphiReferenceEmptyAndInvalidMonth;
    procedure TestDelphiReferenceDateValidationMessage;
  end;

implementation

uses
  SysUtils,
  DateWeekdayAbbreviation;

procedure TTestAHW52DateWeekdayAbbreviation.TestGermanAbbreviationForEachWeekday;
var
  originalSettings: TFormatSettings;
begin
  originalSettings := DefaultFormatSettings;
  try
    DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
    DefaultFormatSettings.DateSeparator := '.';

    AssertEquals('Mo', ResolveDateWeekdayAbbreviation('01.01.2024'));
    AssertEquals('Di', ResolveDateWeekdayAbbreviation('02.01.2024'));
    AssertEquals('Mi', ResolveDateWeekdayAbbreviation('03.01.2024'));
    AssertEquals('Do', ResolveDateWeekdayAbbreviation('04.01.2024'));
    AssertEquals('Fr', ResolveDateWeekdayAbbreviation('05.01.2024'));
    AssertEquals('Sa', ResolveDateWeekdayAbbreviation('06.01.2024'));
    AssertEquals('So', ResolveDateWeekdayAbbreviation('07.01.2024'));
  finally
    DefaultFormatSettings := originalSettings;
  end;
end;

procedure TTestAHW52DateWeekdayAbbreviation.TestInvalidDateReturnsEmpty;
var
  originalSettings: TFormatSettings;
begin
  originalSettings := DefaultFormatSettings;
  try
    DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
    DefaultFormatSettings.DateSeparator := '.';
    AssertEquals('', ResolveDateWeekdayAbbreviation('31.02.2024'));
  finally
    DefaultFormatSettings := originalSettings;
  end;
end;

procedure TTestAHW52DateWeekdayAbbreviation.TestParsingUsesRegionalShortDateFormat;
var
  originalSettings: TFormatSettings;
begin
  originalSettings := DefaultFormatSettings;
  try
    DefaultFormatSettings.ShortDateFormat := 'mm/dd/yyyy';
    DefaultFormatSettings.DateSeparator := '/';
    AssertEquals('Mo', ResolveDateWeekdayAbbreviation('01/01/2024'));
  finally
    DefaultFormatSettings := originalSettings;
  end;
end;

procedure TTestAHW52DateWeekdayAbbreviation.TestDelphiReferenceCenturyAndLeapDates;
var
  originalSettings: TFormatSettings;
begin
  originalSettings := DefaultFormatSettings;
  try
    DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
    DefaultFormatSettings.DateSeparator := '.';
    AssertEquals('Fr', ResolveDateWeekdayAbbreviation('31.12.1999'));
    AssertEquals('Sa', ResolveDateWeekdayAbbreviation('01.01.2000'));
    AssertEquals('Di', ResolveDateWeekdayAbbreviation('29.02.2000'));
    AssertEquals('Mo', ResolveDateWeekdayAbbreviation('01.01.2001'));
  finally
    DefaultFormatSettings := originalSettings;
  end;
end;

procedure TTestAHW52DateWeekdayAbbreviation.TestDelphiReferenceEmptyAndInvalidMonth;
var
  originalSettings: TFormatSettings;
begin
  originalSettings := DefaultFormatSettings;
  try
    DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
    DefaultFormatSettings.DateSeparator := '.';
    AssertEquals('', ResolveDateWeekdayAbbreviation(''));
    AssertEquals('', ResolveDateWeekdayAbbreviation('01.13.2000'));
  finally
    DefaultFormatSettings := originalSettings;
  end;
end;

procedure TTestAHW52DateWeekdayAbbreviation.TestDelphiReferenceDateValidationMessage;
var
  OriginalSettings: TFormatSettings;
begin
  OriginalSettings := DefaultFormatSettings;
  try
    DefaultFormatSettings.ShortDateFormat := 'dd.mm.yyyy';
    DefaultFormatSettings.DateSeparator := '.';
    AssertEquals('', DateValidationMessage('', ' ', ''));
    AssertEquals('', DateValidationMessage('29', '02', '2000'));
    AssertEquals('Datum : 01..1990   Okay ?',
      DateValidationMessage('01', '', '1990'));
    AssertEquals('Datum : 31.02.1990   Okay ?',
      DateValidationMessage('31', '02', '1990'));
    AssertEquals('Datum : 29.02.1900   Okay ?',
      DateValidationMessage('29', '02', '1900'));
  finally
    DefaultFormatSettings := OriginalSettings;
  end;
end;

initialization
  RegisterTest(TTestAHW52DateWeekdayAbbreviation);

end.
