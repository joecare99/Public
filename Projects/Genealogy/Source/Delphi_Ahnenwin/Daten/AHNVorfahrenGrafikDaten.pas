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
  FDaten.tblPersonen7.Open;
  FDaten.tblPersonen7.IndexName := '';
  FDaten.tblPersonen7.IndexName := '';
  FDaten.tblPersonen7.First;
end;

procedure TBDEVorfahrenGrafikQuelle.Positioniere(ANummer: Integer);
begin
  FDaten.tblPersonen7.FindKey([ANummer]);
end;

function TBDEVorfahrenGrafikQuelle.AktuellePerson: TGrafikPersonStammdaten;
begin
  Result.Nummer := FDaten.tblPersonen7Nummer.AsInteger;
  Result.Vater := FDaten.tblPersonen7Vater.AsInteger;
  Result.Mutter := FDaten.tblPersonen7Mutter.AsInteger;
  Result.ID := FDaten.tblPersonen7IDNR.AsString;
  Result.Geschlecht := FDaten.tblPersonen7Geschlecht.AsString;
end;

function TBDEVorfahrenGrafikQuelle.Bildpfad(ANummer: Integer): AnsiString;
begin
  Result := FDatenpfad + '\bilder\b' + IntToStr(ANummer) + 'a.jpg';
  if not FileExists(Result) then Result := '';
end;

end.
