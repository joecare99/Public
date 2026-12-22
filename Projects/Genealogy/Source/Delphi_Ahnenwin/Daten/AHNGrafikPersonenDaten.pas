unit AHNGrafikPersonenDaten;

interface

uses AHNDatenmodul, AHNGrafikPersonenQuelle;

type
  TBDEGrafikPersonenQuelle = class(TGrafikPersonenQuelle)
  private
    FDaten: TDataModule2;
  public
    constructor Create(ADaten: TDataModule2);
    procedure Positioniere(ANummer: Integer); override;
    function Name: AnsiString; override;
    function Vornamen: AnsiString; override;
  end;

implementation

constructor TBDEGrafikPersonenQuelle.Create(ADaten: TDataModule2);
begin
  inherited Create;
  FDaten := ADaten;
end;

procedure TBDEGrafikPersonenQuelle.Positioniere(ANummer: Integer);
begin
  FDaten.tblPersonen7.FindKey([ANummer]);
end;

function TBDEGrafikPersonenQuelle.Name: AnsiString;
begin
  Result := FDaten.tblPersonen7Name.AsString;
end;

function TBDEGrafikPersonenQuelle.Vornamen: AnsiString;
begin
  Result := FDaten.tblPersonen7Vornamen.AsString;
end;

end.
