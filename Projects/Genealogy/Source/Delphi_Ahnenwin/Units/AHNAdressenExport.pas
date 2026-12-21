unit AHNAdressenExport;

interface

type
  TAdressenExportPerson = record
    Geschlecht, Vornamen, Name, Adresse1, Adresse2, PLZ, Ort, Zusatz: AnsiString;
  end;

  TAdressenExportEmpfaenger = procedure(const APerson: TAdressenExportPerson) of object;
  TAdressenExportFortschritt = procedure(ASatz: Integer) of object;
  PAdressenExportDatei = ^TextFile;

  TAdressenExportSchreiber = class
  private
    FDatei: PAdressenExportDatei;
    FAnzahl: Integer;
  public
    constructor Create(var ADatei: TextFile);
    procedure Schreibe(const APerson: TAdressenExportPerson);
    property Anzahl: Integer read FAnzahl;
  end;

function AdressenExportZeile(const APerson: TAdressenExportPerson): AnsiString;

implementation

uses AHNOSBKopie, AHNImportExportFormatStrings;

constructor TAdressenExportSchreiber.Create(var ADatei: TextFile);
begin
  inherited Create;
  FDatei := @ADatei;
  FAnzahl := 0;
  WriteLn(FDatei^, IEAdressenKopf);
end;

procedure TAdressenExportSchreiber.Schreibe(const APerson: TAdressenExportPerson);
begin
  WriteLn(FDatei^, AdressenExportZeile(APerson));
  Inc(FAnzahl);
end;

function AdressenExportZeile(const APerson: TAdressenExportPerson): AnsiString;
var
  Briefanrede, Adressanrede: AnsiString;
begin
  Briefanrede := '';
  Adressanrede := '';
  if UCaseOSB(APerson.Geschlecht) = 'M' then
  begin
    Briefanrede := IEAdressenHerr;
    Adressanrede := IEAdressenHerrn;
  end
  else if UCaseOSB(APerson.Geschlecht) = 'W' then
  begin
    Briefanrede := IEAdressenFrau;
    Adressanrede := IEAdressenFrau;
  end;
  Result := Briefanrede + #9 + Adressanrede + #9 + APerson.Vornamen + #9 +
    APerson.Name + #9 + APerson.Adresse1 + #9 + APerson.Adresse2 + #9 +
    APerson.PLZ + #9 + APerson.Ort + #9 + APerson.Zusatz;
end;

end.
