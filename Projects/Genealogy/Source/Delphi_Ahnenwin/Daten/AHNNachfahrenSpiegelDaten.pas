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
  FDaten.Sortiere(FDaten.PersonenDataSet, soStandard);
  FDaten.Sortiere(FDaten.Ehen2DataSet, soNummer);
  FDaten.Suche(FDaten.PersonenDataSet, [ANummer]);
  FDaten.PersonenDataSet.DisableControls;
end;

procedure TBDENachfahrenSpiegelQuelle.Schliesse(ANummer: Integer);
begin
  try
    FDaten.Sortiere(FDaten.PersonenDataSet, soStandard);
    FDaten.Suche(FDaten.PersonenDataSet, [ANummer]);
  finally
    FDaten.PersonenDataSet.EnableControls;
  end;
end;

function TBDENachfahrenSpiegelQuelle.LesePerson(ANummer: Integer): TGrafikPersonStammdaten;
begin
  FDaten.Suche(FDaten.PersonenDataSet, [ANummer]);
  Result.Nummer := FDaten.PersonenDataSet.FieldByName('Nummer').AsInteger;
  Result.Vater := FDaten.PersonenDataSet.FieldByName('Vater').AsInteger;
  Result.Mutter := FDaten.PersonenDataSet.FieldByName('Mutter').AsInteger;
  Result.ID := FDaten.PersonenDataSet.FieldByName('IDNR').AsString;
  Result.Geschlecht := FDaten.PersonenDataSet.FieldByName('Geschlecht').AsString;
end;

function TBDENachfahrenSpiegelQuelle.LeseVerbindungen(
  ANummer: Integer): TNachfSpiegelVerbindungen;
var
  N: Integer;
begin
  SetLength(Result, 0);
  if FDaten.Suche(FDaten.Ehen2DataSet, [ANummer]) then
    while (not FDaten.Ehen2DataSet.Eof) and
      (FDaten.Ehen2DataSet.FieldByName('Nummer').AsInteger = ANummer) do
    begin
      N := Length(Result);
      SetLength(Result, N + 1);
      Result[N].Partner := FDaten.Ehen2DataSet.FieldByName('Epnum').AsInteger;
      Result[N].Ereignis.Art := FDaten.Ehen2DataSet.FieldByName('Verbind').AsString;
      Result[N].Ereignis.SaTag := FDaten.Ehen2DataSet.FieldByName('Satag').AsString;
      Result[N].Ereignis.SaMonat := FDaten.Ehen2DataSet.FieldByName('Samonat').AsString;
      Result[N].Ereignis.SaJahr := FDaten.Ehen2DataSet.FieldByName('Sajahr').AsString;
      Result[N].Ereignis.SaOrt := FDaten.Ehen2DataSet.FieldByName('Saort').AsString;
      Result[N].Ereignis.HTag := FDaten.Ehen2DataSet.FieldByName('Htag').AsString;
      Result[N].Ereignis.HMonat := FDaten.Ehen2DataSet.FieldByName('Hmonat').AsString;
      Result[N].Ereignis.HJahr := FDaten.Ehen2DataSet.FieldByName('Hjahr').AsString;
      Result[N].Ereignis.HOrt := FDaten.Ehen2DataSet.FieldByName('Hort').AsString;
      FDaten.Ehen2DataSet.Next;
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
  if Geschlecht = 'M' then FDaten.Sortiere(FDaten.PersonenDataSet, soVater)
  else if Geschlecht = 'W' then FDaten.Sortiere(FDaten.PersonenDataSet, soMutter)
  else Exit;
  try
    if FDaten.Suche(FDaten.PersonenDataSet, [ANummer]) then
      while not FDaten.PersonenDataSet.Eof do
      begin
        if (Geschlecht = 'M') and (FDaten.PersonenDataSet.FieldByName('Vater').AsInteger <> ANummer) then Break;
        if (Geschlecht = 'W') and (FDaten.PersonenDataSet.FieldByName('Mutter').AsInteger <> ANummer) then Break;
        N := Length(Result);
        SetLength(Result, N + 1);
        Result[N].Nummer := FDaten.PersonenDataSet.FieldByName('Nummer').AsInteger;
        if Geschlecht = 'M' then
          Result[N].AndererElternteil := FDaten.PersonenDataSet.FieldByName('Mutter').AsInteger
        else
          Result[N].AndererElternteil := FDaten.PersonenDataSet.FieldByName('Vater').AsInteger;
        FDaten.PersonenDataSet.Next;
      end;
  finally
    FDaten.Sortiere(FDaten.PersonenDataSet, soStandard);
  end;
end;

end.
