unit DateWeekdayAbbreviation;

{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}

interface

function ResolveDateWeekdayAbbreviation(const DateText: string): string;
function DateValidationMessage(const DayText, MonthText, YearText: string): string;

implementation

uses
  SysUtils;

function ResolveDateWeekdayAbbreviation(const DateText: string): string;
var
  parsedDate: TDateTime;
begin
  Result := '';
  try
    parsedDate := StrToDate(DateText);
  except
    Exit;
  end;

  case DayOfWeek(parsedDate) of
    1: Result := 'So';
    2: Result := 'Mo';
    3: Result := 'Di';
    4: Result := 'Mi';
    5: Result := 'Do';
    6: Result := 'Fr';
    7: Result := 'Sa';
  end;
end;

function DateValidationMessage(const DayText, MonthText, YearText: string): string;
var
  DateText: string;
  Value: TDateTime;
begin
  Result := '';
  if (Trim(DayText) = '') and (Trim(MonthText) = '') and
    (Trim(YearText) = '') then Exit;
  DateText := DayText + '.' + MonthText + '.' + YearText;
  if not TryStrToDate(DateText, Value) then
    Result := 'Datum : ' + DateText + '   Okay ?';
end;

end.
