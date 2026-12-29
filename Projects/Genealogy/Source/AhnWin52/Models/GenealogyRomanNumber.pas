unit GenealogyRomanNumber;

{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}

interface

procedure FormatGenealogyRomanNumber(const AValue: Integer;
  var AResult: string);

implementation

const
  Tens: array[0..6] of string = ('', 'X', 'XX', 'XXX', 'XL', 'L', 'LX');
  Ones: array[0..9] of string =
    ('', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX');

procedure FormatGenealogyRomanNumber(const AValue: Integer;
  var AResult: string);
begin
  if (AValue < 0) or (AValue > 60) then
    Exit;
  if AValue = 0 then
    AResult := ' '
  else if AValue = 49 then
    AResult := 'IL'
  else
    AResult := Tens[AValue div 10] + Ones[AValue mod 10];
end;

end.
