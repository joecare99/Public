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
  FDaten.tblPersonen7.Open;
  FDaten.tblPersonen7.IndexName := '';
end;

function TBDEFaecherQuelle.LesePerson(ANummer: Integer;
  out APerson: TFaecherPerson): Boolean;
begin
  Result := FDaten.tblPersonen7.FindKey([ANummer]);
  if not Result then Exit;
  APerson.Nummer := FDaten.tblPersonen7Nummer.AsInteger;
  APerson.Vater := FDaten.tblPersonen7Vater.AsInteger;
  APerson.Mutter := FDaten.tblPersonen7Mutter.AsInteger;
  APerson.Name := FDaten.tblPersonen7Name.AsString;
  APerson.Vornamen := FDaten.tblPersonen7Vornamen.AsString;
  APerson.Geburtsjahr := FDaten.tblPersonen7Gebjahr.AsString;
  APerson.Sterbejahr := FDaten.tblPersonen7Stjahr.AsString;
end;

end.
