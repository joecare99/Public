unit AHNVorfahrenGrafikDaten;

interface

uses AHNDatenmodul, AHNVorfahrenGrafikQuelle, AHNGrafikPersonenQuelle;

type
  TBDEVorfahrenGrafikQuelle = class(TVorfahrenGrafikQuelle)
  private
    FDaten: TDataModule2;
    FDatenpfad: AnsiString;
  public
    constructor Create(ADaten: TDataModule2; const ADatenpfad: AnsiString);
    procedure Oeffne; override;
    procedure Positioniere(ANummer: Integer); override;
    function AktuellePerson: TGrafikPersonStammdaten; override;
    function Bildpfad(ANummer: Integer): AnsiString; override;
  end;

implementation

uses SysUtils;

constructor TBDEVorfahrenGrafikQuelle.Create(ADaten: TDataModule2;
  const ADatenpfad: AnsiString);
begin
  inherited Create;
  FDaten := ADaten;
  FDatenpfad := ADatenpfad;
end;

procedure TBDEVorfahrenGrafikQuelle.Oeffne;
begin
  FDaten.Personen7DataSet.Open;
  FDaten.Sortiere(FDaten.Personen7DataSet, soStandard);
  FDaten.Sortiere(FDaten.Personen7DataSet, soStandard);
  FDaten.Personen7DataSet.First;
end;

procedure TBDEVorfahrenGrafikQuelle.Positioniere(ANummer: Integer);
begin
  FDaten.Suche(FDaten.Personen7DataSet, [ANummer]);
end;

function TBDEVorfahrenGrafikQuelle.AktuellePerson: TGrafikPersonStammdaten;
begin
  Result.Nummer := FDaten.Personen7DataSet.FieldByName('Nummer').AsInteger;
  Result.Vater := FDaten.Personen7DataSet.FieldByName('Vater').AsInteger;
  Result.Mutter := FDaten.Personen7DataSet.FieldByName('Mutter').AsInteger;
  Result.ID := FDaten.Personen7DataSet.FieldByName('IDNR').AsString;
  Result.Geschlecht := FDaten.Personen7DataSet.FieldByName('Geschlecht').AsString;
end;

function TBDEVorfahrenGrafikQuelle.Bildpfad(ANummer: Integer): AnsiString;
begin
  Result := FDatenpfad + '\bilder\b' + IntToStr(ANummer) + 'a.jpg';
  if not FileExists(Result) then Result := '';
end;

end.
