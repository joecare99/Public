unit AHNGedcomPersonStartKopie;

interface

uses DB;

type
  TAhnenGedcomPersonStart = record
    GedcomNummer: AnsiString;
    Nummer: Integer;
    Vornamen, Quelle, Quelleg, Quellet, Quelles, Quelleb, Lebt: AnsiString;
  end;

  TAhnenGedcomPhase2PersonStart = record
    Nummer: Integer;
    Vater, Mutter: Integer;
    Lebt: AnsiString;
  end;

procedure SchreibeAhnenGedcomPersonStart(AHeader, Personen: TDataSet;
  const ADatensatz: TAhnenGedcomPersonStart);
procedure BeginneAhnenGedcomPhase2Person(AQuelle: TDataSet;
  const ADatensatz: TAhnenGedcomPhase2PersonStart);
function GedcomGeschlecht(const AWert, ABisher: AnsiString): AnsiString;

implementation

uses SysUtils;

function GedcomGeschlecht(const AWert, ABisher: AnsiString): AnsiString;
var
  Wert: AnsiString;
begin
  Wert := UpperCase(Trim(AWert));
  Result := ABisher;
  if Wert = 'M' then
    Result := 'm'
  else if (Wert = 'F') or (Wert = 'W') then
    Result := 'w'
  else if (Wert = 'X') or (Wert = 'U') then
    Result := 'x';
end;

procedure SchreibeAhnenGedcomPersonStart(AHeader, Personen: TDataSet;
  const ADatensatz: TAhnenGedcomPersonStart);
begin
  AHeader.Append;
  AHeader.FieldByName('A').AsInteger := StrToInt(ADatensatz.GedcomNummer);
  AHeader.FieldByName('N').AsInteger := ADatensatz.Nummer;
  AHeader.Post;

  Personen.Append;
  Personen.FieldByName('Nummer').AsInteger := ADatensatz.Nummer;
  Personen.FieldByName('Vornamen').AsString := ADatensatz.Vornamen;
  Personen.FieldByName('Quelle').AsString := ADatensatz.Quelle;
  Personen.FieldByName('Quelleg').AsString := ADatensatz.Quelleg;
  Personen.FieldByName('Quellet').AsString := ADatensatz.Quellet;
  Personen.FieldByName('Quelles').AsString := ADatensatz.Quelles;
  Personen.FieldByName('Quelleb').AsString := ADatensatz.Quelleb;
  Personen.FieldByName('Lebt').AsString := ADatensatz.Lebt;
end;

procedure BeginneAhnenGedcomPhase2Person(AQuelle: TDataSet;
  const ADatensatz: TAhnenGedcomPhase2PersonStart);
begin
  if (AQuelle.RecordCount = 1) and (ADatensatz.Nummer = 1) then
    AQuelle.Edit
  else
    AQuelle.Append;
  AQuelle.FieldByName('Nummer').AsInteger := ADatensatz.Nummer;
  AQuelle.FieldByName('Vater').AsInteger := ADatensatz.Vater;
  AQuelle.FieldByName('Mutter').AsInteger := ADatensatz.Mutter;
  AQuelle.FieldByName('Lebt').AsString := ADatensatz.Lebt;
end;

end.
