unit AHNVerwandtschaftsTextDienst;

interface

uses Classes, AHNDatenmodul;

procedure ErstelleGrafiktexte(ADaten: TDataModule2; APartner: Integer;
  const AModus: AnsiString; AReligion, ABeruf, AHausname: Boolean;
  AZeilen: TStrings);

implementation

uses AHNVerwandtschaftsTextDaten, AHNVerwandtschaftsTextModell;

procedure ErstelleGrafiktexte(ADaten: TDataModule2; APartner: Integer;
  const AModus: AnsiString; AReligion, ABeruf, AHausname: Boolean;
  AZeilen: TStrings);
var
  Person: TGrafikPerson;
  Verbindungen: TGrafikVerbindungen;
  Optionen: TGrafikTextOptionen;
begin
  Optionen.Religion := AReligion;
  Optionen.Beruf := ABeruf;
  Optionen.Hausname := AHausname;
  Optionen.Vorfahren := Pos('Vorgr', AModus) > 0;
  Optionen.Nachfahren := Pos('Nachgr', AModus) > 0;
  Optionen.MitVerbindungen := APartner > 0;
  LeseGrafiktextDaten(ADaten, Optionen.MitVerbindungen and
    (Optionen.Vorfahren or Optionen.Nachfahren), Person, Verbindungen);
  ErzeugeGrafiktexte(Person, Verbindungen, Optionen, AZeilen);
end;

end.
