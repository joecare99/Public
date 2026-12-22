unit AHNGedcomPersonEreignisQuelleKopie;

interface

uses DBTables;

type
  TAhnenGedcomPersonQuellenart = (
    pgqGeburt, pgqTaufe, pgqTod, pgqBestattung);

  TAhnenGedcomPersonQuellenwert = record
    Text: AnsiString;
    Geaendert: Boolean;
  end;

  TAhnenGedcomPersonEreignisquellen = record
    Werte: array[TAhnenGedcomPersonQuellenart] of
      TAhnenGedcomPersonQuellenwert;
  end;

function ErmittleAhnenGedcomPersonQuellenart(const AEreignis: AnsiString;
  out AQuellenart: TAhnenGedcomPersonQuellenart): Boolean;
procedure BeginneAhnenGedcomPersonEreignisquellen(
  const AGeburt, ATaufe, ATod, ABestattung: AnsiString;
  var AEreignisquellen: TAhnenGedcomPersonEreignisquellen);
procedure FuegeAhnenGedcomPersonEreignisquelleHinzu(
  var AEreignisquellen: TAhnenGedcomPersonEreignisquellen;
  AQuellenart: TAhnenGedcomPersonQuellenart;
  const AQuellentext: AnsiString);
procedure SchreibeAhnenGedcomPersonEreignisquellen(ATabelle: TTable;
  const AEreignisquellen: TAhnenGedcomPersonEreignisquellen);

implementation

uses SysUtils;

function ErmittleAhnenGedcomPersonQuellenart(const AEreignis: AnsiString;
  out AQuellenart: TAhnenGedcomPersonQuellenart): Boolean;
begin
  Result := True;
  if AEreignis = 'BIRT' then
    AQuellenart := pgqGeburt
  else if AEreignis = 'BAPT' then
    AQuellenart := pgqTaufe
  else if AEreignis = 'DEAT' then
    AQuellenart := pgqTod
  else if AEreignis = 'BURI' then
    AQuellenart := pgqBestattung
  else
    Result := False;
end;

procedure BeginneAhnenGedcomPersonEreignisquellen(
  const AGeburt, ATaufe, ATod, ABestattung: AnsiString;
  var AEreignisquellen: TAhnenGedcomPersonEreignisquellen);
begin
  AEreignisquellen.Werte[pgqGeburt].Text := AGeburt;
  AEreignisquellen.Werte[pgqGeburt].Geaendert := False;
  AEreignisquellen.Werte[pgqTaufe].Text := ATaufe;
  AEreignisquellen.Werte[pgqTaufe].Geaendert := False;
  AEreignisquellen.Werte[pgqTod].Text := ATod;
  AEreignisquellen.Werte[pgqTod].Geaendert := False;
  AEreignisquellen.Werte[pgqBestattung].Text := ABestattung;
  AEreignisquellen.Werte[pgqBestattung].Geaendert := False;
end;

procedure FuegeAhnenGedcomPersonEreignisquelleHinzu(
  var AEreignisquellen: TAhnenGedcomPersonEreignisquellen;
  AQuellenart: TAhnenGedcomPersonQuellenart;
  const AQuellentext: AnsiString);
begin
  if Pos(AQuellentext, AEreignisquellen.Werte[AQuellenart].Text) <> 0 then
    Exit;

  if Length(Trim(AEreignisquellen.Werte[AQuellenart].Text)) > 0 then
    AEreignisquellen.Werte[AQuellenart].Text := Trim(
      AEreignisquellen.Werte[AQuellenart].Text + '; ' + AQuellentext)
  else
    AEreignisquellen.Werte[AQuellenart].Text := AQuellentext;
  AEreignisquellen.Werte[AQuellenart].Geaendert := True;
end;

procedure SchreibeAhnenGedcomPersonEreignisquellen(ATabelle: TTable;
  const AEreignisquellen: TAhnenGedcomPersonEreignisquellen);
begin
  if AEreignisquellen.Werte[pgqGeburt].Geaendert then
    ATabelle.FieldByName('Quelleg').AsString :=
      AEreignisquellen.Werte[pgqGeburt].Text;
  if AEreignisquellen.Werte[pgqTaufe].Geaendert then
    ATabelle.FieldByName('Quellet').AsString :=
      AEreignisquellen.Werte[pgqTaufe].Text;
  if AEreignisquellen.Werte[pgqTod].Geaendert then
    ATabelle.FieldByName('Quelles').AsString :=
      AEreignisquellen.Werte[pgqTod].Text;
  if AEreignisquellen.Werte[pgqBestattung].Geaendert then
    ATabelle.FieldByName('Quelleb').AsString :=
      AEreignisquellen.Werte[pgqBestattung].Text;
end;

end.
