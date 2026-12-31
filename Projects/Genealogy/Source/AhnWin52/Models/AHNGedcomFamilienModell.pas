unit AHNGedcomFamilienModell;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

function GedcomPersonGewaehlt(const AAuswahl: AnsiString;
  const ANummerText: AnsiString): Boolean;
function GedcomPaarNeu(var ABisherigePaare: AnsiString;
  APerson, APartner: Integer): Boolean;

implementation

uses AHNHelpers;

function GedcomPersonGewaehlt(const AAuswahl: AnsiString;
  const ANummerText: AnsiString): Boolean;
begin
  Result := Pos(ANummerText + '*', AAuswahl) > 0;
end;

function GedcomPaarNeu(var ABisherigePaare: AnsiString;
  APerson, APartner: Integer): Boolean;
var
  Person, Partner: AnsiString;
begin
  Person := Zahl6(APerson);
  Partner := Zahl6(APartner);
  Result := (Pos('*' + Person + '*' + Partner, ABisherigePaare) = 0) and
    (Pos('*' + Partner + '*' + Person, ABisherigePaare) = 0);
  if Result then
    ABisherigePaare := ABisherigePaare + '*' + Person + '*' + Partner;
end;

end.
