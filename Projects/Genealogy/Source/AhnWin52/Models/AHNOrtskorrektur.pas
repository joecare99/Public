unit AHNOrtskorrektur;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHNPersonenDaten;

function TaufortKorrigieren(ALesen: TTaufortLesen;
  out ANeuerOrt: string): Boolean;

implementation

uses SysUtils;

function TaufortKorrigieren(ALesen: TTaufortLesen;
  out ANeuerOrt: string): Boolean;
begin
  Result := (Trim(ALesen()) = 'Arzbach') or (Trim(ALesen()) = 'Wackersberg');
  if Result then
    ANeuerOrt := string('Tölz');
end;

end.
