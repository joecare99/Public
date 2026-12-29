unit AHNVerwandtschaftsKinderDienst;

interface

uses AHNDatenmodul;

procedure ErgaenzeDirekteGrafikkinder(ADaten: TDataModule2;
  AElternNummer: Integer; var AKette: AnsiString);

implementation

uses AHNVerwandtschaftsKinderDaten, AHNVerwandtschaftsFormat;

procedure ErgaenzeDirekteGrafikkinder(ADaten: TDataModule2;
  AElternNummer: Integer; var AKette: AnsiString);
var
  Kinder: TGrafikKindNummern;
  NummerText: AnsiString;
  I: Integer;
begin
  Kinder := LeseDirekteGrafikkinder(ADaten, AElternNummer);
  for I := 0 to High(Kinder) do
  begin
    FormatiereGrafikNummer(Kinder[I], NummerText);
    if (Kinder[I] > 0) and (Pos(NummerText, AKette) = 0) then
      AKette := AKette + NummerText;
  end;
end;

end.
