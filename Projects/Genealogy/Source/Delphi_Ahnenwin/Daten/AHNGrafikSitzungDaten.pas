unit AHNGrafikSitzungDaten;

interface

uses AHNDatenmodul;

procedure BereiteGrafikdatenVor(ADaten: TDataModule2; AAngezeigtePerson: Integer);
function AktuelleGrafikperson(ADaten: TDataModule2): Integer;

implementation

function AktuelleGrafikperson(ADaten: TDataModule2): Integer;
begin
  Result := ADaten.tblPersonenNummer.AsInteger;
end;

procedure BereiteGrafikdatenVor(ADaten: TDataModule2; AAngezeigtePerson: Integer);
begin
  ADaten.tblPersonen7.Open;
  ADaten.tblPersonen7.IndexName := '';
  ADaten.tblEhen4.Open;
  if (AAngezeigtePerson > 0) and
    (AAngezeigtePerson <> AktuelleGrafikperson(ADaten)) then
    ADaten.tblPersonen.FindKey([AAngezeigtePerson]);
end;

end.
