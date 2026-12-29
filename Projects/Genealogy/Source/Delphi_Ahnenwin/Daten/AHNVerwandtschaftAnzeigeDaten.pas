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
  Result.Nummer := ADaten.tblPersonenNummer.AsInteger;
  Result.Name := ADaten.tblPersonenName.AsString;
  Result.Vornamen := ADaten.tblPersonenVornamen.AsString;
  Result.Geburtsjahr := ADaten.tblPersonenGebjahr.AsString;
  Result.Taufjahr := ADaten.tblPersonenTaufjahr.AsString;
end;

function SucheVerwandtschaftsperson(ADaten: TDataModule2; ANummer: Integer;
  out APerson: TVerwandtschaftAnzeigePerson): Boolean;
begin
  Result := ADaten.tblPersonen.FindKey([ANummer]);
  if Result then APerson := AktuelleVerwandtschaftsperson(ADaten);
end;

function VerwandtschaftspersonenAnzahl(ADaten: TDataModule2): Integer;
begin
  Result := ADaten.tblPersonen.RecordCount;
end;

end.
