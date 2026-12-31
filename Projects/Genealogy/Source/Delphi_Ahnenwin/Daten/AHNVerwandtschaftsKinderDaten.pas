unit AHNVerwandtschaftsKinderDaten;

interface

uses AHNDatenmodul;

type
  TGrafikKindNummern = array of Integer;

function LeseDirekteGrafikkinder(ADaten: TDataModule2;
  AElternNummer: Integer): TGrafikKindNummern;

implementation

uses SysUtils;

function LeseDirekteGrafikkinder(ADaten: TDataModule2;
  AElternNummer: Integer): TGrafikKindNummern;
var
  Geschlecht: AnsiString;
  Indexname: TSortierung;
  Anzahl: Integer;
begin
  SetLength(Result, 0);
  ADaten.Sortiere(ADaten.Personen7DataSet, soStandard);
  if not ADaten.Suche(ADaten.Personen7DataSet, [AElternNummer]) then Exit;
  Geschlecht := UpperCase(ADaten.Personen7DataSet.FieldByName('Geschlecht').AsString);
  if Geschlecht = 'M' then Indexname := soVater
  else if Geschlecht = 'W' then Indexname := soMutter
  else Exit;
  ADaten.Sortiere(ADaten.Personen7DataSet, Indexname);
  if not ADaten.Suche(ADaten.Personen7DataSet, [AElternNummer]) then
  begin
    ADaten.Sortiere(ADaten.Personen7DataSet, soStandard);
    Exit;
  end;
  while not ADaten.Personen7DataSet.Eof do
  begin
    if (Geschlecht = 'M') and
      (ADaten.Personen7DataSet.FieldByName('Vater').AsInteger <> AElternNummer) then Break;
    if (Geschlecht = 'W') and
      (ADaten.Personen7DataSet.FieldByName('Mutter').AsInteger <> AElternNummer) then Break;
    Anzahl := Length(Result);
    SetLength(Result, Anzahl + 1);
    Result[Anzahl] := ADaten.Personen7DataSet.FieldByName('Nummer').AsInteger;
    ADaten.Personen7DataSet.Next;
  end;
  ADaten.Sortiere(ADaten.Personen7DataSet, soStandard);
  ADaten.Suche(ADaten.Personen7DataSet, [AElternNummer]);
end;

end.
