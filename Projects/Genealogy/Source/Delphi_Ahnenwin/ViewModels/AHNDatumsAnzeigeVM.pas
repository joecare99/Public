unit AHNDatumsAnzeigeVM;

interface

uses AHNPersonenDaten, AHNEheDaten;

type
  TDatumsAnzeigeViewModel = class
  private
    FPersonenDatumLesen: TPersonenDatumLesen;
    FEheDatumLesen: TEheDatumLesen;
    FPersonenalterSpeichern: TPersonenalterSpeichern;
    function BerechnePersonenalter(const ADaten: TPersonenAltersdaten): string;
  public
    constructor Create(APersonenDatumLesen: TPersonenDatumLesen;
      AEheDatumLesen: TEheDatumLesen; APersonenalterSpeichern: TPersonenalterSpeichern);
    function PersonenWochentag(ADatum: TAHNPersonenDatum): string;
    function EheWochentag(ADatum: TAHNEheDatum): string;
    procedure AktualisierePersonenalter;
    procedure PersonenalterFeldVerlassen(Sender: TObject);
  end;

implementation

uses AHNDatumsDaten, AHNHelpers;

constructor TDatumsAnzeigeViewModel.Create(APersonenDatumLesen: TPersonenDatumLesen;
  AEheDatumLesen: TEheDatumLesen; APersonenalterSpeichern: TPersonenalterSpeichern);
begin
  inherited Create;
  FPersonenDatumLesen := APersonenDatumLesen;
  FEheDatumLesen := AEheDatumLesen;
  FPersonenalterSpeichern := APersonenalterSpeichern;
end;

function TDatumsAnzeigeViewModel.BerechnePersonenalter(
  const ADaten: TPersonenAltersdaten): string;
begin
  Result := AltersText(ADaten.Geburt.Tag, ADaten.Geburt.Monat,
    ADaten.Geburt.Jahr, ADaten.Tod.Jahr, ADaten.Tod.Monat, ADaten.Tod.Tag,
    ADaten.Taufe.Jahr, ADaten.Taufe.Monat, ADaten.Taufe.Tag);
end;

procedure TDatumsAnzeigeViewModel.AktualisierePersonenalter;
begin
  FPersonenalterSpeichern(BerechnePersonenalter);
end;

procedure TDatumsAnzeigeViewModel.PersonenalterFeldVerlassen(Sender: TObject);
begin
  AktualisierePersonenalter;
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
