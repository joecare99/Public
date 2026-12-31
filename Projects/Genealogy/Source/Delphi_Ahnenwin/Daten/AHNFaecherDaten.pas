unit AHNFaecherDaten;

interface

uses AHNDatenmodul, AHNFaecherQuelle;

type
  TBDEFaecherQuelle = class(TFaecherQuelle)
  private
    FDaten: TDataModule2;
  public
    constructor Create(ADaten: TDataModule2);
    procedure Oeffne; override;
    function LesePerson(ANummer: Integer;
      out APerson: TFaecherPerson): Boolean; override;
  end;

implementation

constructor TBDEFaecherQuelle.Create(ADaten: TDataModule2);
begin
  inherited Create;
  FDaten := ADaten;
end;

procedure TBDEFaecherQuelle.Oeffne;
begin
  FDaten.Personen7DataSet.Open;
  FDaten.Sortiere(FDaten.Personen7DataSet, soStandard);
end;

function TBDEFaecherQuelle.LesePerson(ANummer: Integer;
  out APerson: TFaecherPerson): Boolean;
begin
  Result := FDaten.Suche(FDaten.Personen7DataSet, [ANummer]);
  if not Result then Exit;
  APerson.Nummer := FDaten.Personen7DataSet.FieldByName('Nummer').AsInteger;
  APerson.Vater := FDaten.Personen7DataSet.FieldByName('Vater').AsInteger;
  APerson.Mutter := FDaten.Personen7DataSet.FieldByName('Mutter').AsInteger;
  APerson.Name := FDaten.Personen7DataSet.FieldByName('Name').AsString;
  APerson.Vornamen := FDaten.Personen7DataSet.FieldByName('Vornamen').AsString;
  APerson.Geburtsjahr := FDaten.Personen7DataSet.FieldByName('Gebjahr').AsString;
  APerson.Sterbejahr := FDaten.Personen7DataSet.FieldByName('Stjahr').AsString;
end;

end.
