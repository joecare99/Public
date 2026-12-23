unit AHNZeichenHelfer;

interface

function UCaseOSB(const AText: AnsiString): AnsiString;
function MaskiereTastenkurzzeichen(const AText: string): string;

implementation

uses SysUtils;

function MaskiereTastenkurzzeichen(const AText: string): string;
begin
  Result := StringReplace(AText, '&', '&&', [rfReplaceAll]);
end;

function UCaseOSB(const AText: AnsiString): AnsiString;
var
  i: Integer;
  c: string;
begin
  Result := '';
  for i := 1 to Length(AText) do
  begin
    c := Copy(AText, i, 1);
    if c = Chr(228) then
      Result := Result + Chr(196)
    else if c = Chr(246) then
      Result := Result + Chr(214)
    else if c = Chr(252) then
      Result := Result + Chr(220)
    else
      Result := Result + UpperCase(c);
  end;
end;

end.
