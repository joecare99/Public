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
  FDaten.tblPersonen7.Open;
  FDaten.tblPersonen7.IndexName := '';
  FDaten.tblEhen4.Open;
  FDaten.tblEhen4.IndexName := 'num';
end;

function TBDEVerwandtschaftsQuelle.SuchePerson(ANummer: Integer;
  out APerson: TVerwandtschaftPerson): Boolean;
begin
  Result := FDaten.tblPersonen7.FindKey([ANummer]);
  if Result then
  begin
    APerson.Nummer := FDaten.tblPersonen7Nummer.AsInteger;
    APerson.Vater := FDaten.tblPersonen7Vater.AsInteger;
    APerson.Mutter := FDaten.tblPersonen7Mutter.AsInteger;
  end;
end;

function TBDEVerwandtschaftsQuelle.SucheVerbindungen(ANummer: Integer): Boolean;
begin
  Result := FDaten.tblEhen4.FindKey([ANummer]);
end;

function TBDEVerwandtschaftsQuelle.VerbindungVerfuegbar: Boolean;
begin
  Result := not FDaten.tblEhen4.Eof;
end;

function TBDEVerwandtschaftsQuelle.VerbindungsPerson: Integer;
begin
  Result := FDaten.tblEhen4Nummer.AsInteger;
end;

function TBDEVerwandtschaftsQuelle.VerbindungsPartner: Integer;
begin
  Result := FDaten.tblEhen4Epnum.AsInteger;
end;

procedure TBDEVerwandtschaftsQuelle.NaechsteVerbindung;
begin
  FDaten.tblEhen4.Next;
end;

end.
