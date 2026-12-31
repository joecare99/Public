unit AHNVorfahrenSpiegelDaten;

interface

uses AHNDatenmodul, AHNVorfahrenSpiegelQuelle;

type
  TBDEVorfahrenSpiegelQuelle = class(TVorfahrenSpiegelQuelle)
  private
    FDaten: TDataModule2;
  public
    constructor Create(ADaten: TDataModule2);
    procedure Oeffne(ANummer: Integer); override;
    function LesePerson(ANummer: Integer): TSpiegelPerson; override;
    function LeseVerbindung(ANummer, APartner: Integer;
      out AVerbindung: TSpiegelVerbindung): Boolean; override;
    procedure Positioniere(ANummer: Integer); override;
  end;

implementation

constructor TBDEVorfahrenSpiegelQuelle.Create(ADaten: TDataModule2);
begin
  inherited Create;
  FDaten := ADaten;
end;

procedure TBDEVorfahrenSpiegelQuelle.Oeffne(ANummer: Integer);
begin
  FDaten.PersonenDataSet.Open;
  FDaten.Sortiere(FDaten.PersonenDataSet, soStandard);
  FDaten.Suche(FDaten.PersonenDataSet, [ANummer]);
  FDaten.Ehen2DataSet.Open;
  FDaten.Sortiere(FDaten.Ehen2DataSet, soNummer);
end;

procedure TBDEVorfahrenSpiegelQuelle.Positioniere(ANummer: Integer);
begin
  FDaten.Suche(FDaten.PersonenDataSet, [ANummer]);
end;

function TBDEVorfahrenSpiegelQuelle.LesePerson(ANummer: Integer): TSpiegelPerson;
begin
  Positioniere(ANummer);
  Result.Nummer := FDaten.PersonenDataSet.FieldByName('Nummer').AsInteger;
  Result.Vater := FDaten.PersonenDataSet.FieldByName('Vater').AsInteger;
  Result.Mutter := FDaten.PersonenDataSet.FieldByName('Mutter').AsInteger;
  Result.Geschlecht := FDaten.PersonenDataSet.FieldByName('Geschlecht').AsString;
  Result.ID := FDaten.PersonenDataSet.FieldByName('IDNR').AsString;
  Result.Religion := FDaten.PersonenDataSet.FieldByName('Religion').AsString;
end;

function TBDEVorfahrenSpiegelQuelle.LeseVerbindung(ANummer, APartner: Integer;
  out AVerbindung: TSpiegelVerbindung): Boolean;
begin
  Result := False;
  FDaten.Ehen2DataSet.First;
  if FDaten.Suche(FDaten.Ehen2DataSet, [ANummer]) then
    while (not FDaten.Ehen2DataSet.Eof) and
      (FDaten.Ehen2DataSet.FieldByName('Nummer').AsInteger = ANummer) do
    begin
      if FDaten.Ehen2DataSet.FieldByName('Epnum').AsInteger = APartner then
      begin
        AVerbindung.Art := FDaten.Ehen2DataSet.FieldByName('Verbind').AsString;
        AVerbindung.SaTag := FDaten.Ehen2DataSet.FieldByName('Satag').AsString;
        AVerbindung.SaMonat := FDaten.Ehen2DataSet.FieldByName('Samonat').AsString;
        AVerbindung.SaJahr := FDaten.Ehen2DataSet.FieldByName('Sajahr').AsString;
        AVerbindung.SaOrt := FDaten.Ehen2DataSet.FieldByName('Saort').AsString;
        AVerbindung.HTag := FDaten.Ehen2DataSet.FieldByName('Htag').AsString;
        AVerbindung.HMonat := FDaten.Ehen2DataSet.FieldByName('Hmonat').AsString;
        AVerbindung.HJahr := FDaten.Ehen2DataSet.FieldByName('Hjahr').AsString;
        AVerbindung.HOrt := FDaten.Ehen2DataSet.FieldByName('Hort').AsString;
        Result := True;
        Break;
      end;
      FDaten.Ehen2DataSet.Next;
    end;
end;

end.
