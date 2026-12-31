unit AHNNachfahrenGrafikDaten;

interface

uses AHNDatenmodul, AHNGrafikPersonenQuelle, AHNNachfahrenGrafikQuelle;

type
  TBDENachfahrenGrafikQuelle = class(TNachfahrenGrafikQuelle)
  private
    FDaten: TDataModule2;
    FDatenpfad: AnsiString;
  public
    constructor Create(ADaten: TDataModule2; const ADatenpfad: AnsiString);
    function PruefeStart(ANummer, AJahresfilter: Integer): Boolean; override;
    procedure Standardindex; override;
    function Positioniere(ANummer: Integer): Boolean; override;
    function AktuellePerson: TGrafikPersonStammdaten; override;
    function StarteVerbindungen(ANummer: Integer): Boolean; override;
    function VerbindungAktiv(ANummer: Integer): Boolean; override;
    function Partnernummer: Integer; override;
    procedure NaechsteVerbindung; override;
    function KinderZuPartner(ANummer: Integer;
      const APartnerGeschlecht: AnsiString): TGrafikKinder; override;
    function DirekteKinder(ANummer: Integer): TGrafikKindListe; override;
    function Bildpfad(ANummer: Integer): AnsiString; override;
  end;

implementation

uses SysUtils, AHNHelpers, AHNVerwandtschaftsKinderDaten;

constructor TBDENachfahrenGrafikQuelle.Create(ADaten: TDataModule2;
  const ADatenpfad: AnsiString);
begin
  inherited Create;
  FDaten := ADaten;
  FDatenpfad := ADatenpfad;
end;

function TBDENachfahrenGrafikQuelle.PruefeStart(ANummer, AJahresfilter: Integer): Boolean;
var
  Geschlecht: AnsiString;
begin
  if AJahresfilter > 1 then
  begin
    FDaten.Personen7DataSet.Filter := jahrFilterText(AJahresfilter);
    FDaten.Personen7DataSet.Filtered := True;
  end;
  FDaten.Suche(FDaten.Personen7DataSet, [ANummer]);
  Geschlecht := UpperCase(FDaten.Personen7DataSet.FieldByName('Geschlecht').AsString);
  if Geschlecht = 'M' then FDaten.Sortiere(FDaten.Personen7DataSet, soVater);
  if Geschlecht = 'W' then FDaten.Sortiere(FDaten.Personen7DataSet, soMutter);
  FDaten.Suche(FDaten.Personen7DataSet, [ANummer]);
  Result := FDaten.Suche(FDaten.Personen7DataSet, [ANummer]);
end;

procedure TBDENachfahrenGrafikQuelle.Standardindex;
begin
  FDaten.Sortiere(FDaten.Personen7DataSet, soStandard);
end;

function TBDENachfahrenGrafikQuelle.Positioniere(ANummer: Integer): Boolean;
begin
  Result := FDaten.Suche(FDaten.Personen7DataSet, [ANummer]);
end;

function TBDENachfahrenGrafikQuelle.AktuellePerson: TGrafikPersonStammdaten;
begin
  Result.Nummer := FDaten.Personen7DataSet.FieldByName('Nummer').AsInteger;
  Result.Vater := FDaten.Personen7DataSet.FieldByName('Vater').AsInteger;
  Result.Mutter := FDaten.Personen7DataSet.FieldByName('Mutter').AsInteger;
  Result.ID := FDaten.Personen7DataSet.FieldByName('IDNR').AsString;
  Result.Geschlecht := FDaten.Personen7DataSet.FieldByName('Geschlecht').AsString;
end;

function TBDENachfahrenGrafikQuelle.StarteVerbindungen(ANummer: Integer): Boolean;
begin
  FDaten.Sortiere(FDaten.Ehen4DataSet, soNummer);
  Result := FDaten.Suche(FDaten.Ehen4DataSet, [ANummer]);
end;

function TBDENachfahrenGrafikQuelle.VerbindungAktiv(ANummer: Integer): Boolean;
begin
  Result := (not FDaten.Ehen4DataSet.Eof) and
    (FDaten.Ehen4DataSet.FieldByName('Nummer').AsInteger = ANummer);
end;

function TBDENachfahrenGrafikQuelle.Partnernummer: Integer;
begin
  Result := FDaten.Ehen4DataSet.FieldByName('Epnum').AsInteger;
end;

procedure TBDENachfahrenGrafikQuelle.NaechsteVerbindung;
begin
  FDaten.Ehen4DataSet.Next;
end;

function TBDENachfahrenGrafikQuelle.KinderZuPartner(ANummer: Integer;
  const APartnerGeschlecht: AnsiString): TGrafikKinder;
var
  Geschlecht: AnsiString;
  N: Integer;
begin
  SetLength(Result, 0);
  Geschlecht := UpperCase(APartnerGeschlecht);
  if Geschlecht = 'M' then FDaten.Sortiere(FDaten.Personen7DataSet, soVater)
  else if Geschlecht = 'W' then FDaten.Sortiere(FDaten.Personen7DataSet, soMutter)
  else
  begin
    Standardindex;
    Exit;
  end;
  if FDaten.Suche(FDaten.Personen7DataSet, [ANummer]) then
    while not FDaten.Personen7DataSet.Eof do
    begin
      if (Geschlecht = 'M') and (FDaten.Personen7DataSet.FieldByName('Vater').AsInteger <> ANummer) then Break;
      if (Geschlecht = 'W') and (FDaten.Personen7DataSet.FieldByName('Mutter').AsInteger <> ANummer) then Break;
      N := Length(Result);
      SetLength(Result, N + 1);
      Result[N].Nummer := FDaten.Personen7DataSet.FieldByName('Nummer').AsInteger;
      if Geschlecht = 'M' then
        Result[N].AndererElternteil := FDaten.Personen7DataSet.FieldByName('Mutter').AsInteger
      else
        Result[N].AndererElternteil := FDaten.Personen7DataSet.FieldByName('Vater').AsInteger;
      FDaten.Personen7DataSet.Next;
    end;
  Standardindex;
end;

function TBDENachfahrenGrafikQuelle.DirekteKinder(ANummer: Integer): TGrafikKindListe;
var
  Kinder: TGrafikKindNummern;
  I: Integer;
begin
  Kinder := LeseDirekteGrafikkinder(FDaten, ANummer);
  SetLength(Result, Length(Kinder));
  for I := 0 to High(Kinder) do Result[I] := Kinder[I];
end;

function TBDENachfahrenGrafikQuelle.Bildpfad(ANummer: Integer): AnsiString;
begin
  Result := FDatenpfad + '\bilder\b' + IntToStr(ANummer) + 'a.jpg';
  if not FileExists(Result) then Result := '';
end;

end.
