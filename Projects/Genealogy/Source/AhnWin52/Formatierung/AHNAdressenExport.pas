unit AHNAdressenExport;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses AHNAdressenVertrag;

type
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

uses AHNZeichenHelfer, AHNImportExportFormatStrings;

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
