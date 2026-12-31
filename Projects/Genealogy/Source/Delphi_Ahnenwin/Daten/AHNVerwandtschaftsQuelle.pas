unit AHNVerwandtschaftsQuelle;

interface

uses AHNDatenmodul, AHNVerwandtschaftsPruefung;

type
  TBDEVerwandtschaftsQuelle = class(TVerwandtschaftsQuelle)
  private
    FDaten: TDataModule2;
  public
    constructor Create(ADaten: TDataModule2);
    procedure Oeffne; override;
    function SuchePerson(ANummer: Integer;
      out APerson: TVerwandtschaftPerson): Boolean; override;
    function SucheVerbindungen(ANummer: Integer): Boolean; override;
    function VerbindungVerfuegbar: Boolean; override;
    function VerbindungsPerson: Integer; override;
    function VerbindungsPartner: Integer; override;
    procedure NaechsteVerbindung; override;
  end;

implementation

constructor TBDEVerwandtschaftsQuelle.Create(ADaten: TDataModule2);
begin
  inherited Create;
  FDaten := ADaten;
end;

procedure TBDEVerwandtschaftsQuelle.Oeffne;
begin
  FDaten.Personen7DataSet.Open;
  FDaten.Sortiere(FDaten.Personen7DataSet, soStandard);
  FDaten.Ehen4DataSet.Open;
  FDaten.Sortiere(FDaten.Ehen4DataSet, soNummer);
end;

function TBDEVerwandtschaftsQuelle.SuchePerson(ANummer: Integer;
  out APerson: TVerwandtschaftPerson): Boolean;
begin
  Result := FDaten.Suche(FDaten.Personen7DataSet, [ANummer]);
  if Result then
  begin
    APerson.Nummer := FDaten.Personen7DataSet.FieldByName('Nummer').AsInteger;
    APerson.Vater := FDaten.Personen7DataSet.FieldByName('Vater').AsInteger;
    APerson.Mutter := FDaten.Personen7DataSet.FieldByName('Mutter').AsInteger;
  end;
end;

function TBDEVerwandtschaftsQuelle.SucheVerbindungen(ANummer: Integer): Boolean;
begin
  Result := FDaten.Suche(FDaten.Ehen4DataSet, [ANummer]);
end;

function TBDEVerwandtschaftsQuelle.VerbindungVerfuegbar: Boolean;
begin
  Result := not FDaten.Ehen4DataSet.Eof;
end;

function TBDEVerwandtschaftsQuelle.VerbindungsPerson: Integer;
begin
  Result := FDaten.Ehen4DataSet.FieldByName('Nummer').AsInteger;
end;

function TBDEVerwandtschaftsQuelle.VerbindungsPartner: Integer;
begin
  Result := FDaten.Ehen4DataSet.FieldByName('Epnum').AsInteger;
end;

procedure TBDEVerwandtschaftsQuelle.NaechsteVerbindung;
begin
  FDaten.Ehen4DataSet.Next;
end;

end.
