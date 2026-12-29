unit AHNRegisterDienst;

interface

uses Classes, AHNDatenmodul;

procedure BereiteRegisterVor(ADaten: TDataModule2; AEintraege: TStrings;
  ANamensregister: Boolean);

implementation

uses AHNRegisterModell, AHNImportExportFormatStrings;

procedure BereiteRegisterVor(ADaten: TDataModule2; AEintraege: TStrings;
  ANamensregister: Boolean);
var
  Alt, Name, Zusatz: AnsiString;
  I: Integer;
  Aktion: TRegisterAktion;
begin
  ADaten.BeginneRegisteraufbau;
  Alt := '';
  for I := 0 to AEintraege.Count - 1 do
  begin
    Aktion := RegisterEintrag(AEintraege[I], Alt, ANamensregister, Name, Zusatz);
    case Aktion of
      raAnhaengen:
        ADaten.HaengeRegisterZusatzAn(IERegisterZusatzTrenner, Zusatz);
      raNeu:
        ADaten.FuegeRegistereintragHinzu(Name, Zusatz);
    end;
    if Aktion in [raNeu, raNurNameMerken] then
      Alt := Name;
  end;
  ADaten.BeendeRegisteraufbau;
end;

end.
