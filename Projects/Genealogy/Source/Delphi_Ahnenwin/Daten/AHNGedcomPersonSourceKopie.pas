unit AHNGedcomPersonSourceKopie;

interface

uses DBTables;

type
  TAhnenGedcomPersonQuelle = record
    Text: AnsiString;
    Geaendert: Boolean;
  end;

procedure BeginneAhnenGedcomPersonQuelle(const ABisher: AnsiString;
  var ADatensatz: TAhnenGedcomPersonQuelle);
procedure FuegeAhnenGedcomPersonQuelleHinzu(
  var ADatensatz: TAhnenGedcomPersonQuelle; const AQuellentext: AnsiString);
procedure SchreibeAhnenGedcomPersonQuelle(AQuelle: TTable;
  const ADatensatz: TAhnenGedcomPersonQuelle);

implementation

uses SysUtils;

procedure BeginneAhnenGedcomPersonQuelle(const ABisher: AnsiString;
  var ADatensatz: TAhnenGedcomPersonQuelle);
begin
  ADatensatz.Text := ABisher;
  ADatensatz.Geaendert := False;
end;

procedure FuegeAhnenGedcomPersonQuelleHinzu(
  var ADatensatz: TAhnenGedcomPersonQuelle; const AQuellentext: AnsiString);
begin
  if Pos(AQuellentext, ADatensatz.Text) <> 0 then
    Exit;

  if Length(Trim(ADatensatz.Text)) > 0 then
    ADatensatz.Text := Trim(ADatensatz.Text + '; ' + AQuellentext)
  else
    ADatensatz.Text := AQuellentext;
  ADatensatz.Geaendert := True;
end;

procedure SchreibeAhnenGedcomPersonQuelle(AQuelle: TTable;
  const ADatensatz: TAhnenGedcomPersonQuelle);
begin
  if ADatensatz.Geaendert then
    AQuelle.FieldByName('Quelle').AsString := ADatensatz.Text;
end;

end.
