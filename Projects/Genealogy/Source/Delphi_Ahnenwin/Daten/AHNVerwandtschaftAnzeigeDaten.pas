unit AHNVerwandtschaftAnzeigeDaten;

interface

uses AHNDatenmodul, AHNVerwandtschaftsPruefung;

function AktuelleVerwandtschaftsperson(
  ADaten: TDataModule2): TVerwandtschaftAnzeigePerson;
function SucheVerwandtschaftsperson(ADaten: TDataModule2; ANummer: Integer;
  out APerson: TVerwandtschaftAnzeigePerson): Boolean;
function VerwandtschaftspersonenAnzahl(ADaten: TDataModule2): Integer;

implementation

function AktuelleVerwandtschaftsperson(
  ADaten: TDataModule2): TVerwandtschaftAnzeigePerson;
begin
  Result.Nummer := ADaten.PersonenDataSet.FieldByName('Nummer').AsInteger;
  Result.Name := ADaten.PersonenDataSet.FieldByName('Name').AsString;
  Result.Vornamen := ADaten.PersonenDataSet.FieldByName('Vornamen').AsString;
  Result.Geburtsjahr := ADaten.PersonenDataSet.FieldByName('Gebjahr').AsString;
  Result.Taufjahr := ADaten.PersonenDataSet.FieldByName('Taufjahr').AsString;
end;

function SucheVerwandtschaftsperson(ADaten: TDataModule2; ANummer: Integer;
  out APerson: TVerwandtschaftAnzeigePerson): Boolean;
begin
  Result := ADaten.Suche(ADaten.PersonenDataSet, [ANummer]);
  if Result then APerson := AktuelleVerwandtschaftsperson(ADaten);
end;

function VerwandtschaftspersonenAnzahl(ADaten: TDataModule2): Integer;
begin
  Result := ADaten.PersonenDataSet.RecordCount;
end;

end.
