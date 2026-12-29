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
  APerson.Name := ADaten.tblPersonen7Name.AsString;
  APerson.Vornamen := ADaten.tblPersonen7Vornamen.AsString;
  APerson.Religion := ADaten.tblPersonen7Religion.AsString;
  APerson.Beruf := ADaten.tblPersonen7Beruf.AsString;
  APerson.Hausname := ADaten.tblPersonen7Hausname.AsString;
  APerson.Geburt.Tag := ADaten.tblPersonen7Gebtag.AsString;
  APerson.Geburt.Monat := ADaten.tblPersonen7Gebmonat.AsString;
  APerson.Geburt.Jahr := ADaten.tblPersonen7Gebjahr.AsString;
  APerson.Geburt.Ort := ADaten.tblPersonen7Gebort.AsString;
  APerson.Taufe.Tag := ADaten.tblPersonen7Tauftag.AsString;
  APerson.Taufe.Monat := ADaten.tblPersonen7Taufmonat.AsString;
  APerson.Taufe.Jahr := ADaten.tblPersonen7Taufjahr.AsString;
  APerson.Taufe.Ort := ADaten.tblPersonen7Taufort.AsString;
  APerson.Tod.Tag := ADaten.tblPersonen7Sttag.AsString;
  APerson.Tod.Monat := ADaten.tblPersonen7Stmonat.AsString;
  APerson.Tod.Jahr := ADaten.tblPersonen7Stjahr.AsString;
  APerson.Tod.Ort := ADaten.tblPersonen7Stort.AsString;
  APerson.Begraebnis.Tag := ADaten.tblPersonen7Begtag.AsString;
  APerson.Begraebnis.Monat := ADaten.tblPersonen7Begmonat.AsString;
  APerson.Begraebnis.Jahr := ADaten.tblPersonen7Begjahr.AsString;
  APerson.Begraebnis.Ort := ADaten.tblPersonen7Begort.AsString;
  SetLength(AVerbindungen, 0);
  if not AMitVerbindungen then Exit;
  ADaten.tblEhen4.IndexName := 'num';
  ADaten.tblEhen4.First;
  if not ADaten.tblEhen4.FindKey([ADaten.tblPersonen7Nummer.AsInteger]) then
    Exit;
  while (not ADaten.tblEhen4.Eof) and
    (ADaten.tblEhen4Nummer.AsInteger = ADaten.tblPersonen7Nummer.AsInteger) do
  begin
    I := Length(AVerbindungen);
    SetLength(AVerbindungen, I + 1);
    AVerbindungen[I].Art := ADaten.tblEhen4Verbind.AsString;
    AVerbindungen[I].Standesamt.Tag := ADaten.tblEhen4Satag.AsString;
    AVerbindungen[I].Standesamt.Monat := ADaten.tblEhen4Samonat.AsString;
    AVerbindungen[I].Standesamt.Jahr := ADaten.tblEhen4Sajahr.AsString;
    AVerbindungen[I].Standesamt.Ort := ADaten.tblEhen4Saort.AsString;
    AVerbindungen[I].Kirche.Tag := ADaten.tblEhen4Htag.AsString;
    AVerbindungen[I].Kirche.Monat := ADaten.tblEhen4Hmonat.AsString;
    AVerbindungen[I].Kirche.Jahr := ADaten.tblEhen4Hjahr.AsString;
    AVerbindungen[I].Kirche.Ort := ADaten.tblEhen4Hort.AsString;
    ADaten.tblEhen4.Next;
  end;
end;

end.
