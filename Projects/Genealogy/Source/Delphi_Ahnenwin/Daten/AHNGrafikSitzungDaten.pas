unit AHNGrafikSitzungDaten;

interface

uses AHNDatenmodul;

procedure BereiteGrafikdatenVor(ADaten: TDataModule2; AAngezeigtePerson: Integer);
function AktuelleGrafikperson(ADaten: TDataModule2): Integer;

implementation

function AktuelleGrafikperson(ADaten: TDataModule2): Integer;
begin
  Result := ADaten.PersonenDataSet.FieldByName('Nummer').AsInteger;
end;

procedure BereiteGrafikdatenVor(ADaten: TDataModule2; AAngezeigtePerson: Integer);
begin
  ADaten.Personen7DataSet.Open;
  ADaten.Sortiere(ADaten.Personen7DataSet, soStandard);
  ADaten.Ehen4DataSet.Open;
  if (AAngezeigtePerson > 0) and
    (AAngezeigtePerson <> AktuelleGrafikperson(ADaten)) then
    ADaten.Suche(ADaten.PersonenDataSet, [AAngezeigtePerson]);
end;

end.
