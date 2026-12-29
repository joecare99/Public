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
    FDaten.tblPersonen7.Filter := jahrFilterText(AJahresfilter);
    FDaten.tblPersonen7.Filtered := True;
  end;
  FDaten.tblPersonen7.FindKey([ANummer]);
  Geschlecht := UpperCase(FDaten.tblPersonen7Geschlecht.AsString);
  if Geschlecht = 'M' then FDaten.tblPersonen7.IndexName := 'vat';
  if Geschlecht = 'W' then FDaten.tblPersonen7.IndexName := 'mut';
  FDaten.tblPersonen7.FindKey([ANummer]);
  Result := FDaten.tblPersonen7.FindKey([ANummer]);
end;

procedure TBDENachfahrenGrafikQuelle.Standardindex;
begin
  FDaten.tblPersonen7.IndexName := '';
end;

function TBDENachfahrenGrafikQuelle.Positioniere(ANummer: Integer): Boolean;
begin
  Result := FDaten.tblPersonen7.FindKey([ANummer]);
end;

function TBDENachfahrenGrafikQuelle.AktuellePerson: TGrafikPersonStammdaten;
begin
  Result.Nummer := FDaten.tblPersonen7Nummer.AsInteger;
  Result.Vater := FDaten.tblPersonen7Vater.AsInteger;
  Result.Mutter := FDaten.tblPersonen7Mutter.AsInteger;
  Result.ID := FDaten.tblPersonen7IDNR.AsString;
  Result.Geschlecht := FDaten.tblPersonen7Geschlecht.AsString;
end;

function TBDENachfahrenGrafikQuelle.StarteVerbindungen(ANummer: Integer): Boolean;
begin
  FDaten.tblEhen4.IndexName := 'num';
  Result := FDaten.tblEhen4.FindKey([ANummer]);
end;

function TBDENachfahrenGrafikQuelle.VerbindungAktiv(ANummer: Integer): Boolean;
begin
  Result := (not FDaten.tblEhen4.Eof) and
    (FDaten.tblEhen4Nummer.AsInteger = ANummer);
end;

function TBDENachfahrenGrafikQuelle.Partnernummer: Integer;
begin
  Result := FDaten.tblEhen4Epnum.AsInteger;
end;

procedure TBDENachfahrenGrafikQuelle.NaechsteVerbindung;
begin
  FDaten.tblEhen4.Next;
end;

function TBDENachfahrenGrafikQuelle.KinderZuPartner(ANummer: Integer;
  const APartnerGeschlecht: AnsiString): TGrafikKinder;
var
  Geschlecht: AnsiString;
  N: Integer;
begin
  SetLength(Result, 0);
  Geschlecht := UpperCase(APartnerGeschlecht);
  if Geschlecht = 'M' then FDaten.tblPersonen7.IndexName := 'vat'
  else if Geschlecht = 'W' then FDaten.tblPersonen7.IndexName := 'mut'
  else
  begin
    Standardindex;
    Exit;
  end;
  if FDaten.tblPersonen7.FindKey([ANummer]) then
    while not FDaten.tblPersonen7.Eof do
    begin
      if (Geschlecht = 'M') and (FDaten.tblPersonen7Vater.AsInteger <> ANummer) then Break;
      if (Geschlecht = 'W') and (FDaten.tblPersonen7Mutter.AsInteger <> ANummer) then Break;
      N := Length(Result);
      SetLength(Result, N + 1);
      Result[N].Nummer := FDaten.tblPersonen7Nummer.AsInteger;
      if Geschlecht = 'M' then
        Result[N].AndererElternteil := FDaten.tblPersonen7Mutter.AsInteger
      else
        Result[N].AndererElternteil := FDaten.tblPersonen7Vater.AsInteger;
      FDaten.tblPersonen7.Next;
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
