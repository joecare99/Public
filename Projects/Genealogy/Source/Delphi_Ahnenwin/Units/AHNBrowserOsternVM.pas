unit AHNBrowserOsternVM;

{-------------------------------------------------------------------------------
  AHNBrowserOsternVM (formerly Unit10VM) - ViewModel des Browser-/Osterfensters (TForm10).

  Die GauSS'sche Osterberechnung wird hier als reine Funktion angeboten
  und ist ohne Datei/UI testbar. TForm10.rechnen schreibt weiterhin die
  XML-Datei, ueberlaesst die Datumswerte aber dem ViewModel.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNGlobals, AHNHelpers;

type
  TForm10ViewModel = class(TViewModelBase)
  public
    constructor Create(AJahr: Integer); reintroduce; virtual;
    { Oster sonntag nach der GauSS-Formel des Originals. }
    class function OsterDatum(AJahr: Integer): TDateTime; static;
    { Erster der 18 ausgegebenen Sonntage (Ostern - 62 Tage). }
    class function ErsterSonntag(AJahr: Integer): TDateTime; static;
    {Die 18 Sonntagsnamen, je 12 Zeichen im Original-String.}
    class function SonntagsName(AIndex: Integer): AnsiString; static;
  end;

implementation

constructor TForm10ViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
end;

class function TForm10ViewModel.OsterDatum(AJahr: Integer): TDateTime;
var
  J, B, M, Q, S, O, D: Integer;
begin
  J := AJahr mod 4;
  B := AJahr mod 7;
  M := ((AJahr div 100) * 8 + 13) div 25 - 2;
  Q := (15 + (AJahr div 100) - (AJahr div 400) - M) mod 30;
  S := ((AJahr div 100) + 6) mod 7;
  O := (13 * Q + M) mod 30;
  if O = 29 then
    O := 28
  else if (O = 28) and (Q >= 11) then
    O := 27;
  D := (2 * J + 4 * B + 6 * O + S) mod 7;
  Result := EncodeDate(AJahr, 3, 21) + O + D + 1.0;
end;

class function TForm10ViewModel.ErsterSonntag(AJahr: Integer): TDateTime;
begin
  Result := OsterDatum(AJahr) - 63.0;
end;

class function TForm10ViewModel.SonntagsName(AIndex: Integer): AnsiString;
const
  Namen: array[1..18] of AnsiString = (
    'Septuagesima', 'Sexagesima', 'Estomihi', 'Invocavit',
    'Reminiscere', 'Oculi', 'Laetare', 'Judica', 'Palmarum',
    'Ostern', 'Quasimodo', 'Misericordia', 'Jubilate', 'Cantate',
    'Rogate', 'Exaudi', 'Pfingsten', 'Trinitatis');
begin
  if (AIndex >= 1) and (AIndex <= 18) then
    Result := Namen[AIndex]
  else
    Result := '';
end;

end.
