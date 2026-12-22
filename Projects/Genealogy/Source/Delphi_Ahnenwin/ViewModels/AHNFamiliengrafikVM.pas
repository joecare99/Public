unit AHNFamiliengrafikVM;

{-------------------------------------------------------------------------------
  AHNFamiliengrafikVM (formerly Unit11VM) - ViewModel der Familien-Grafik (TForm11).

  Die reine Koordinaten- und Filterlogik der Grafik wohnt hier und ist
  ohne Canvas/Form testbar. TForm11 bleibt die View.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNGlobals, AHNHelpers;

type
  TForm11ViewModel = class(TViewModelBase)
  public
    constructor Create(AJahr: Integer); reintroduce; virtual;
    { X-Koordinate einer Jahreszahl: Round((Jahr-Minimum)*Skala)+14+Offset. }
    class function JahrX(AYear, AMinimum, AOffset: Integer;
      AScale: Double): Int64; static;
    { Y-Koordinate des Punktes ober- oder unterhalb der Linie. }
    class function PunktY(AY: Integer; AOffset: Single;
      AAbove: Boolean; AFactor: Double): Integer; static;
  end;

implementation

constructor TForm11ViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
end;

class function TForm11ViewModel.JahrX(AYear, AMinimum, AOffset: Integer;
  AScale: Double): Int64;
begin
  Result := Round((AYear - AMinimum) * AScale) + 14 + AOffset;
end;

class function TForm11ViewModel.PunktY(AY: Integer; AOffset: Single;
  AAbove: Boolean; AFactor: Double): Integer;
begin
  if AAbove then
    Result := AY - Round(AOffset * AFactor)
  else
    Result := AY + Round(AOffset * AFactor);
end;

end.
