unit AHNGrafikQuellenDaten;

interface

uses AHNDatenmodul, AHNGrafikDatenQuelle, AHNGrafikTextQuelle, AHNGrafikPersonenQuelle,
  AHNVorfahrenGrafikQuelle, AHNNachfahrenGrafikQuelle,
  AHNVorfahrenSpiegelQuelle, AHNNachfahrenSpiegelQuelle, AHNVerwandtschaftsPruefung,
  AHNFaecherQuelle;

type
  TBDEGrafikDatenQuelle = class(TGrafikDatenQuelle)
  private
    FDaten: TDataModule2;
  public
    constructor Create(ADaten: TDataModule2);
    procedure BereiteVor(AAngezeigtePerson: Integer); override;
    function AktuellePerson: Integer; override;
    function AktuelleVerwandtschaftsperson: TVerwandtschaftAnzeigePerson; override;
    function SucheVerwandtschaftsperson(ANummer: Integer;
      out APerson: TVerwandtschaftAnzeigePerson): Boolean; override;
    function PersonenAnzahl: Integer; override;
    function SindBlutsverwandt(AErste, AZweite: Integer): Boolean; override;
    function NeueTextQuelle: TGrafikTextQuelle; override;
    function NeuePersonenQuelle: TGrafikPersonenQuelle; override;
    function NeueVorfahrenQuelle(const ADatenpfad: AnsiString): TVorfahrenGrafikQuelle; override;
    function NeueFaecherQuelle: TFaecherQuelle; override;
    function NeueNachfahrenQuelle(const ADatenpfad: AnsiString): TNachfahrenGrafikQuelle; override;
    function NeueVorfahrenSpiegelQuelle: TVorfahrenSpiegelQuelle; override;
    function NeueNachfahrenSpiegelQuelle: TNachfahrenSpiegelQuelle; override;
  end;

implementation

uses AHNVerwandtschaftsTextDienst, AHNGrafikPersonenDaten,
  AHNVorfahrenGrafikDaten, AHNNachfahrenGrafikDaten,
  AHNVorfahrenSpiegelDaten, AHNNachfahrenSpiegelDaten,
  AHNGrafikSitzungDaten, AHNVerwandtschaftAnzeigeDaten,
  AHNVerwandtschaftsPruefDienst, AHNFaecherDaten;

constructor TBDEGrafikDatenQuelle.Create(ADaten: TDataModule2);
begin
  inherited Create;
  FDaten := ADaten;
end;

procedure TBDEGrafikDatenQuelle.BereiteVor(AAngezeigtePerson: Integer);
begin
  BereiteGrafikdatenVor(FDaten, AAngezeigtePerson);
end;

function TBDEGrafikDatenQuelle.AktuellePerson: Integer;
begin
  Result := AktuelleGrafikperson(FDaten);
end;

function TBDEGrafikDatenQuelle.AktuelleVerwandtschaftsperson: TVerwandtschaftAnzeigePerson;
begin
  Result := AHNVerwandtschaftAnzeigeDaten.AktuelleVerwandtschaftsperson(FDaten);
end;

function TBDEGrafikDatenQuelle.SucheVerwandtschaftsperson(ANummer: Integer;
  out APerson: TVerwandtschaftAnzeigePerson): Boolean;
begin
  Result := AHNVerwandtschaftAnzeigeDaten.SucheVerwandtschaftsperson(FDaten, ANummer, APerson);
end;

function TBDEGrafikDatenQuelle.PersonenAnzahl: Integer;
begin
  Result := VerwandtschaftspersonenAnzahl(FDaten);
end;

function TBDEGrafikDatenQuelle.SindBlutsverwandt(AErste, AZweite: Integer): Boolean;
begin
  Result := AHNVerwandtschaftsPruefDienst.SindBlutsverwandt(FDaten, AErste, AZweite);
end;

function TBDEGrafikDatenQuelle.NeueTextQuelle: TGrafikTextQuelle;
begin
  Result := TBDEGrafikTextQuelle.Create(FDaten);
end;

function TBDEGrafikDatenQuelle.NeuePersonenQuelle: TGrafikPersonenQuelle;
begin
  Result := TBDEGrafikPersonenQuelle.Create(FDaten);
end;

function TBDEGrafikDatenQuelle.NeueFaecherQuelle: TFaecherQuelle;
begin
  Result := TBDEFaecherQuelle.Create(FDaten);
end;

function TBDEGrafikDatenQuelle.NeueVorfahrenQuelle(
  const ADatenpfad: AnsiString): TVorfahrenGrafikQuelle;
begin
  Result := TBDEVorfahrenGrafikQuelle.Create(FDaten, ADatenpfad);
end;

function TBDEGrafikDatenQuelle.NeueNachfahrenQuelle(
  const ADatenpfad: AnsiString): TNachfahrenGrafikQuelle;
begin
  Result := TBDENachfahrenGrafikQuelle.Create(FDaten, ADatenpfad);
end;

function TBDEGrafikDatenQuelle.NeueVorfahrenSpiegelQuelle: TVorfahrenSpiegelQuelle;
begin
  Result := TBDEVorfahrenSpiegelQuelle.Create(FDaten);
end;

function TBDEGrafikDatenQuelle.NeueNachfahrenSpiegelQuelle: TNachfahrenSpiegelQuelle;
begin
  Result := TBDENachfahrenSpiegelQuelle.Create(FDaten);
end;

end.
