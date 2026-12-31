unit AHNVerwandtschaftsTextDaten;

interface

uses AHNDatenmodul, AHNVerwandtschaftsTextModell;

procedure LeseGrafiktextDaten(ADaten: TDataModule2; AMitVerbindungen: Boolean;
  out APerson: TGrafikPerson; out AVerbindungen: TGrafikVerbindungen);

implementation

procedure LeseGrafiktextDaten(ADaten: TDataModule2; AMitVerbindungen: Boolean;
  out APerson: TGrafikPerson; out AVerbindungen: TGrafikVerbindungen);
var
  I: Integer;
begin
  APerson.Name := ADaten.Personen7DataSet.FieldByName('Name').AsString;
  APerson.Vornamen := ADaten.Personen7DataSet.FieldByName('Vornamen').AsString;
  APerson.Religion := ADaten.Personen7DataSet.FieldByName('Religion').AsString;
  APerson.Beruf := ADaten.Personen7DataSet.FieldByName('Beruf').AsString;
  APerson.Hausname := ADaten.Personen7DataSet.FieldByName('Hausname').AsString;
  APerson.Geburt.Tag := ADaten.Personen7DataSet.FieldByName('Gebtag').AsString;
  APerson.Geburt.Monat := ADaten.Personen7DataSet.FieldByName('Gebmonat').AsString;
  APerson.Geburt.Jahr := ADaten.Personen7DataSet.FieldByName('Gebjahr').AsString;
  APerson.Geburt.Ort := ADaten.Personen7DataSet.FieldByName('Gebort').AsString;
  APerson.Taufe.Tag := ADaten.Personen7DataSet.FieldByName('Tauftag').AsString;
  APerson.Taufe.Monat := ADaten.Personen7DataSet.FieldByName('Taufmonat').AsString;
  APerson.Taufe.Jahr := ADaten.Personen7DataSet.FieldByName('Taufjahr').AsString;
  APerson.Taufe.Ort := ADaten.Personen7DataSet.FieldByName('Taufort').AsString;
  APerson.Tod.Tag := ADaten.Personen7DataSet.FieldByName('Sttag').AsString;
  APerson.Tod.Monat := ADaten.Personen7DataSet.FieldByName('Stmonat').AsString;
  APerson.Tod.Jahr := ADaten.Personen7DataSet.FieldByName('Stjahr').AsString;
  APerson.Tod.Ort := ADaten.Personen7DataSet.FieldByName('Stort').AsString;
  APerson.Begraebnis.Tag := ADaten.Personen7DataSet.FieldByName('Begtag').AsString;
  APerson.Begraebnis.Monat := ADaten.Personen7DataSet.FieldByName('Begmonat').AsString;
  APerson.Begraebnis.Jahr := ADaten.Personen7DataSet.FieldByName('Begjahr').AsString;
  APerson.Begraebnis.Ort := ADaten.Personen7DataSet.FieldByName('Begort').AsString;
  SetLength(AVerbindungen, 0);
  if not AMitVerbindungen then Exit;
  ADaten.Sortiere(ADaten.Ehen4DataSet, soNummer);
  ADaten.Ehen4DataSet.First;
  if not ADaten.Suche(ADaten.Ehen4DataSet, [ADaten.Personen7DataSet.FieldByName('Nummer').AsInteger]) then
    Exit;
  while (not ADaten.Ehen4DataSet.Eof) and
    (ADaten.Ehen4DataSet.FieldByName('Nummer').AsInteger = ADaten.Personen7DataSet.FieldByName('Nummer').AsInteger) do
  begin
    I := Length(AVerbindungen);
    SetLength(AVerbindungen, I + 1);
    AVerbindungen[I].Art := ADaten.Ehen4DataSet.FieldByName('Verbind').AsString;
    AVerbindungen[I].Standesamt.Tag := ADaten.Ehen4DataSet.FieldByName('Satag').AsString;
    AVerbindungen[I].Standesamt.Monat := ADaten.Ehen4DataSet.FieldByName('Samonat').AsString;
    AVerbindungen[I].Standesamt.Jahr := ADaten.Ehen4DataSet.FieldByName('Sajahr').AsString;
    AVerbindungen[I].Standesamt.Ort := ADaten.Ehen4DataSet.FieldByName('Saort').AsString;
    AVerbindungen[I].Kirche.Tag := ADaten.Ehen4DataSet.FieldByName('Htag').AsString;
    AVerbindungen[I].Kirche.Monat := ADaten.Ehen4DataSet.FieldByName('Hmonat').AsString;
    AVerbindungen[I].Kirche.Jahr := ADaten.Ehen4DataSet.FieldByName('Hjahr').AsString;
    AVerbindungen[I].Kirche.Ort := ADaten.Ehen4DataSet.FieldByName('Hort').AsString;
    ADaten.Ehen4DataSet.Next;
  end;
end;

end.
