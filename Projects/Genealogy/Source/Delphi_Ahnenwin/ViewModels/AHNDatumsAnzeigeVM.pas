unit AHNDatumsAnzeigeVM;

interface

uses AHNPersonenDaten, AHNEheDaten;

type
  TDatumsAnzeigeViewModel = class
  private
    FPersonenDatumLesen: TPersonenDatumLesen;
    FEheDatumLesen: TEheDatumLesen;
  public
    constructor Create(APersonenDatumLesen: TPersonenDatumLesen;
      AEheDatumLesen: TEheDatumLesen);
    function PersonenWochentag(ADatum: TAHNPersonenDatum): string;
    function EheWochentag(ADatum: TAHNEheDatum): string;
  end;

implementation

uses AHNDatumsDaten, AHNHelpers;

constructor TDatumsAnzeigeViewModel.Create(APersonenDatumLesen: TPersonenDatumLesen;
  AEheDatumLesen: TEheDatumLesen);
begin
  inherited Create;
  FPersonenDatumLesen := APersonenDatumLesen;
  FEheDatumLesen := AEheDatumLesen;
end;

function TDatumsAnzeigeViewModel.PersonenWochentag(ADatum: TAHNPersonenDatum): string;
var
  Teile: TAHNDatumsTeile;
begin
  FPersonenDatumLesen(ADatum, Teile);
  Result := WochentagName(Teile.Tag + '.' + Teile.Monat + '.' + Teile.Jahr);
end;

function TDatumsAnzeigeViewModel.EheWochentag(ADatum: TAHNEheDatum): string;
var
  Teile: TAHNDatumsTeile;
begin
  FEheDatumLesen(ADatum, Teile);
  Result := WochentagName(Teile.Tag + '.' + Teile.Monat + '.' + Teile.Jahr);
end;

end.
