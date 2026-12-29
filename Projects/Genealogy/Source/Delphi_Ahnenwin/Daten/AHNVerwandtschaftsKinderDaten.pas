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
  Geschlecht, Indexname: AnsiString;
  Anzahl: Integer;
begin
  SetLength(Result, 0);
  ADaten.tblPersonen7.IndexName := '';
  if not ADaten.tblPersonen7.FindKey([AElternNummer]) then Exit;
  Geschlecht := UpperCase(ADaten.tblPersonen7Geschlecht.AsString);
  if Geschlecht = 'M' then Indexname := 'vat'
  else if Geschlecht = 'W' then Indexname := 'mut'
  else Exit;
  ADaten.tblPersonen7.IndexName := Indexname;
  if not ADaten.tblPersonen7.FindKey([AElternNummer]) then
  begin
    ADaten.tblPersonen7.IndexName := '';
    Exit;
  end;
  while not ADaten.tblPersonen7.Eof do
  begin
    if (Geschlecht = 'M') and
      (ADaten.tblPersonen7Vater.AsInteger <> AElternNummer) then Break;
    if (Geschlecht = 'W') and
      (ADaten.tblPersonen7Mutter.AsInteger <> AElternNummer) then Break;
    Anzahl := Length(Result);
    SetLength(Result, Anzahl + 1);
    Result[Anzahl] := ADaten.tblPersonen7Nummer.AsInteger;
    ADaten.tblPersonen7.Next;
  end;
  ADaten.tblPersonen7.IndexName := '';
  ADaten.tblPersonen7.FindKey([AElternNummer]);
end;

end.
