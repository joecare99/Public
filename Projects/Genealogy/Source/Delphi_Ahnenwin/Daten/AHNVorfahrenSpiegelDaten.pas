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
  FDaten.tblPersonen.Open;
  FDaten.tblPersonen.IndexName := '';
  FDaten.tblPersonen.FindKey([ANummer]);
  FDaten.tblEhen2.Open;
  FDaten.tblEhen2.IndexName := 'num';
end;

procedure TBDEVorfahrenSpiegelQuelle.Positioniere(ANummer: Integer);
begin
  FDaten.tblPersonen.FindKey([ANummer]);
end;

function TBDEVorfahrenSpiegelQuelle.LesePerson(ANummer: Integer): TSpiegelPerson;
begin
  Positioniere(ANummer);
  Result.Nummer := FDaten.tblPersonenNummer.AsInteger;
  Result.Vater := FDaten.tblPersonenVater.AsInteger;
  Result.Mutter := FDaten.tblPersonenMutter.AsInteger;
  Result.Geschlecht := FDaten.tblPersonenGeschlecht.AsString;
  Result.ID := FDaten.tblPersonenIDNR.AsString;
  Result.Religion := FDaten.tblPersonenReligion.AsString;
end;

function TBDEVorfahrenSpiegelQuelle.LeseVerbindung(ANummer, APartner: Integer;
  out AVerbindung: TSpiegelVerbindung): Boolean;
begin
  Result := False;
  FDaten.tblEhen2.First;
  if FDaten.tblEhen2.FindKey([ANummer]) then
    while (not FDaten.tblEhen2.Eof) and
      (FDaten.tblEhen2Nummer.AsInteger = ANummer) do
    begin
      if FDaten.tblEhen2Epnum.AsInteger = APartner then
      begin
        AVerbindung.Art := FDaten.tblEhen2Verbind.AsString;
        AVerbindung.SaTag := FDaten.tblEhen2Satag.AsString;
        AVerbindung.SaMonat := FDaten.tblEhen2Samonat.AsString;
        AVerbindung.SaJahr := FDaten.tblEhen2Sajahr.AsString;
        AVerbindung.SaOrt := FDaten.tblEhen2Saort.AsString;
        AVerbindung.HTag := FDaten.tblEhen2Htag.AsString;
        AVerbindung.HMonat := FDaten.tblEhen2Hmonat.AsString;
        AVerbindung.HJahr := FDaten.tblEhen2Hjahr.AsString;
        AVerbindung.HOrt := FDaten.tblEhen2Hort.AsString;
        Result := True;
        Break;
      end;
      FDaten.tblEhen2.Next;
    end;
end;

end.
