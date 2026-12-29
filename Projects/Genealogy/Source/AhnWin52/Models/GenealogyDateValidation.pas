unit GenealogyDateValidation;

{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}

interface

function BuildGenealogyDateValidationMessage(const ADay, AMonth,
  AYear: string): string;

implementation

uses
  SysUtils;

function BuildGenealogyDateValidationMessage(const ADay, AMonth,
  AYear: string): string;
var
  DateText: string;
  ParsedDate: TDateTime;
begin
  Result := '';
  if (Trim(ADay) = '') and (Trim(AMonth) = '') and (Trim(AYear) = '') then
    Exit;

  DateText := ADay + '.' + AMonth + '.' + AYear;
  if not TryStrToDate(DateText, ParsedDate, DefaultFormatSettings) then
    Result := 'Datum : ' + DateText + '   Okay ?';
end;

end.
