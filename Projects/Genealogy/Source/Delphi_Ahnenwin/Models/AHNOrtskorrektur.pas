unit AHNOrtskorrektur;

interface

uses AHNPersonenDaten;

function TaufortKorrigieren(ALesen: TTaufortLesen;
  out ANeuerOrt: string): Boolean;

implementation

uses SysUtils;

function TaufortKorrigieren(ALesen: TTaufortLesen;
  out ANeuerOrt: string): Boolean;
begin
  Result := (Trim(ALesen) = 'Arzbach') or (Trim(ALesen) = 'Wackersberg');
  if Result then
    ANeuerOrt := 'T' + #$F6 + 'lz';
end;

end.
