unit GenealogyAgeText;

{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}

interface

function BuildGenealogyAgeText(const ABirthDay, ABirthMonth, ABirthYear,
  ADeathYear, ADeathMonth, ADeathDay, ABaptismYear, ABaptismMonth,
  ABaptismDay: string): string;

implementation

uses
  SysUtils, DateUtils;

function BuildGenealogyAgeText(const ABirthDay, ABirthMonth, ABirthYear,
  ADeathYear, ADeathMonth, ADeathDay, ABaptismYear, ABaptismMonth,
  ABaptismDay: string): string;
var
  BirthDay, BirthMonth, BirthYear: string;
  UseBaptismDate, DatesValid: Boolean;
  BirthDate, DeathDate: TDateTime;
  DayDifference, MonthDifference, YearDifference: Integer;
  BirthDayValue, BirthMonthValue, BirthYearValue: Integer;
  DeathDayValue, DeathMonthValue, DeathYearValue: Integer;
  DayText, MonthText, YearText: string;
begin
  Result := '';
  BirthDay := ABirthDay;
  BirthMonth := ABirthMonth;
  BirthYear := ABirthYear;
  UseBaptismDate := Trim(BirthYear) = '';
  if UseBaptismDate then
  begin
    BirthDay := ABaptismDay;
    BirthMonth := ABaptismMonth;
    BirthYear := ABaptismYear;
  end;

  DatesValid :=
    TryStrToDate(BirthDay + '.' + BirthMonth + '.' + BirthYear, BirthDate) and
    TryStrToDate(ADeathDay + '.' + ADeathMonth + '.' + ADeathYear, DeathDate);
  if DatesValid then
    DatesValid :=
      TryStrToInt(BirthDay, BirthDayValue) and
      TryStrToInt(BirthMonth, BirthMonthValue) and
      TryStrToInt(BirthYear, BirthYearValue) and
      TryStrToInt(ADeathDay, DeathDayValue) and
      TryStrToInt(ADeathMonth, DeathMonthValue) and
      TryStrToInt(ADeathYear, DeathYearValue);
  if DatesValid then
  begin
    DayDifference := DeathDayValue - BirthDayValue;
    MonthDifference := DeathMonthValue - BirthMonthValue;
    YearDifference := DeathYearValue - BirthYearValue;
    if DayDifference < 0 then
    begin
      Dec(MonthDifference);
      DayDifference := DaysInAMonth(BirthYearValue, BirthMonthValue) -
        BirthDayValue + DeathDayValue;
    end;
    if MonthDifference < 0 then
    begin
      Dec(YearDifference);
      Inc(MonthDifference, 12);
    end;

    DayText := '';
    MonthText := '';
    YearText := '';
    if DayDifference > 0 then
      DayText := IntToStr(DayDifference) + ' T';
    if MonthDifference > 0 then
      MonthText := IntToStr(MonthDifference) + ' M ';
    if YearDifference > 0 then
      YearText := IntToStr(YearDifference) + ' J ';
    if UseBaptismDate then
      Result := YearText
    else
      Result := DayText + MonthText + YearText;
    Exit;
  end;

  if (Trim(BirthYear) <> '') and (Trim(ADeathYear) <> '') and
    TryStrToInt(ADeathYear, DeathYearValue) and
    TryStrToInt(BirthYear, BirthYearValue) then
    Result := IntToStr(DeathYearValue - BirthYearValue) + ' J';
  if (Trim(BirthDay) <> '') or (Trim(BirthMonth) <> '') or
    (Trim(ADeathDay) <> '') or (Trim(ADeathMonth) <> '') then
    if TryStrToInt(ADeathYear, DeathYearValue) and
      TryStrToInt(BirthYear, BirthYearValue) then
      Result := 'ca. ' +
        IntToStr(DeathYearValue - BirthYearValue) + ' J';
end;

end.
