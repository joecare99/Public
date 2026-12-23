unit AHNNachfahrenSpiegelDaten;

interface

uses AHNDatenmodul, AHNGrafikPersonenQuelle, AHNNachfahrenGrafikQuelle,
  AHNNachfahrenSpiegelQuelle;

type
  TBDENachfahrenSpiegelQuelle = class(TNachfahrenSpiegelQuelle)
  private
    FDaten: TDataModule2;
  public
    constructor Create(ADaten: TDataModule2);
    procedure Oeffne(ANummer: Integer); override;
    function LesePerson(ANummer: Integer): TGrafikPersonStammdaten; override;
    function LeseVerbindungen(ANummer: Integer): TNachfSpiegelVerbindungen; override;
    function LeseKinder(ANummer: Integer;
      const AGeschlecht: AnsiString): TGrafikKinder; override;
    procedure Schliesse(ANummer: Integer); override;
  end;

implementation

uses SysUtils;

constructor TBDENachfahrenSpiegelQuelle.Create(ADaten: TDataModule2);
begin
  inherited Create;
  FDaten := ADaten;
end;

procedure TBDENachfahrenSpiegelQuelle.Oeffne(ANummer: Integer);
begin
  FDaten.tblPersonen.IndexName := '';
  FDaten.tblEhen2.IndexName := 'num';
  FDaten.tblPersonen.FindKey([ANummer]);
  FDaten.tblPersonen.DisableControls;
end;

procedure TBDENachfahrenSpiegelQuelle.Schliesse(ANummer: Integer);
begin
  try
    FDaten.tblPersonen.IndexName := '';
    FDaten.tblPersonen.FindKey([ANummer]);
  finally
    FDaten.tblPersonen.EnableControls;
  end;
end;

function TBDENachfahrenSpiegelQuelle.LesePerson(ANummer: Integer): TGrafikPersonStammdaten;
begin
  FDaten.tblPersonen.FindKey([ANummer]);
  Result.Nummer := FDaten.tblPersonenNummer.AsInteger;
  Result.Vater := FDaten.tblPersonenVater.AsInteger;
  Result.Mutter := FDaten.tblPersonenMutter.AsInteger;
  Result.ID := FDaten.tblPersonenIDNR.AsString;
  Result.Geschlecht := FDaten.tblPersonenGeschlecht.AsString;
end;

function TBDENachfahrenSpiegelQuelle.LeseVerbindungen(
  ANummer: Integer): TNachfSpiegelVerbindungen;
var
  N: Integer;
begin
  SetLength(Result, 0);
  if FDaten.tblEhen2.FindKey([ANummer]) then
    while (not FDaten.tblEhen2.Eof) and
      (FDaten.tblEhen2Nummer.AsInteger = ANummer) do
    begin
      N := Length(Result);
      SetLength(Result, N + 1);
      Result[N].Partner := FDaten.tblEhen2Epnum.AsInteger;
      Result[N].Ereignis.Art := FDaten.tblEhen2Verbind.AsString;
      Result[N].Ereignis.SaTag := FDaten.tblEhen2Satag.AsString;
      Result[N].Ereignis.SaMonat := FDaten.tblEhen2Samonat.AsString;
      Result[N].Ereignis.SaJahr := FDaten.tblEhen2Sajahr.AsString;
      Result[N].Ereignis.SaOrt := FDaten.tblEhen2Saort.AsString;
      Result[N].Ereignis.HTag := FDaten.tblEhen2Htag.AsString;
      Result[N].Ereignis.HMonat := FDaten.tblEhen2Hmonat.AsString;
      Result[N].Ereignis.HJahr := FDaten.tblEhen2Hjahr.AsString;
      Result[N].Ereignis.HOrt := FDaten.tblEhen2Hort.AsString;
      FDaten.tblEhen2.Next;
    end;
end;

function TBDENachfahrenSpiegelQuelle.LeseKinder(ANummer: Integer;
  const AGeschlecht: AnsiString): TGrafikKinder;
var
  Geschlecht: AnsiString;
  N: Integer;
begin
  SetLength(Result, 0);
  Geschlecht := UpperCase(AGeschlecht);
  if Geschlecht = 'M' then FDaten.tblPersonen.IndexName := 'vat'
  else if Geschlecht = 'W' then FDaten.tblPersonen.IndexName := 'mut'
  else Exit;
  try
    if FDaten.tblPersonen.FindKey([ANummer]) then
      while not FDaten.tblPersonen.Eof do
      begin
        if (Geschlecht = 'M') and (FDaten.tblPersonenVater.AsInteger <> ANummer) then Break;
        if (Geschlecht = 'W') and (FDaten.tblPersonenMutter.AsInteger <> ANummer) then Break;
        N := Length(Result);
        SetLength(Result, N + 1);
        Result[N].Nummer := FDaten.tblPersonenNummer.AsInteger;
        if Geschlecht = 'M' then
          Result[N].AndererElternteil := FDaten.tblPersonenMutter.AsInteger
        else
          Result[N].AndererElternteil := FDaten.tblPersonenVater.AsInteger;
        FDaten.tblPersonen.Next;
      end;
  finally
    FDaten.tblPersonen.IndexName := '';
  end;
end;

end.
