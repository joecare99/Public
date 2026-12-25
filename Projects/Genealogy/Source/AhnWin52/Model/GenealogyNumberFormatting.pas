unit GenealogyNumberFormatting;

{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}

interface

function FormatGenealogyNumber25(const AValue: Extended): string;

implementation

uses
  SysUtils, StrUtils;

function FormatGenealogyNumber25(const AValue: Extended): string;
begin
  Result := RightStr(StringOfChar(' ', 25) + FloatToStr(AValue), 25);
end;

end.
