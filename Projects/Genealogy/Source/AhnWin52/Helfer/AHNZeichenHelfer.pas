unit AHNZeichenHelfer;

{ Portierte Zeichenhilfen der Referenz; UCaseOSB nutzt im UTF-8-Port die
  Unicode-faehige Umwandlung aus AHNHelpers. }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

function UCaseOSB(const AText: AnsiString): AnsiString;
function MaskiereTastenkurzzeichen(const AText: string): string;

implementation

uses SysUtils, AHNHelpers;

function MaskiereTastenkurzzeichen(const AText: string): string;
begin
  Result := StringReplace(AText, '&', '&&', [rfReplaceAll]);
end;

function UCaseOSB(const AText: AnsiString): AnsiString;
begin
  Result := UmlautObercase(AText);
end;

end.
