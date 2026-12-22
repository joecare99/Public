unit AHNGedcomPersonContactKopie;

interface

uses DBTables;

type
  TAhnenGedcomPersonKontakt = record
    Ema, Tel, Ur: AnsiString;
    EmaVorhanden, TelVorhanden, UrVorhanden: Boolean;
  end;

procedure LeereAhnenGedcomPersonKontakt(var ADatensatz: TAhnenGedcomPersonKontakt);
procedure SetzeAhnenGedcomPersonEmail(
  var ADatensatz: TAhnenGedcomPersonKontakt; const AWert: AnsiString);
procedure SetzeAhnenGedcomPersonTelefon(
  var ADatensatz: TAhnenGedcomPersonKontakt; const AWert: AnsiString);
procedure SetzeAhnenGedcomPersonWebadresse(
  var ADatensatz: TAhnenGedcomPersonKontakt; const AWert: AnsiString);
procedure SchreibeAhnenGedcomPersonKontakt(AQuelle: TTable;
  const ADatensatz: TAhnenGedcomPersonKontakt);

implementation

procedure LeereAhnenGedcomPersonKontakt(var ADatensatz: TAhnenGedcomPersonKontakt);
begin
  ADatensatz.Ema := '';
  ADatensatz.Tel := '';
  ADatensatz.Ur := '';
  ADatensatz.EmaVorhanden := False;
  ADatensatz.TelVorhanden := False;
  ADatensatz.UrVorhanden := False;
end;

procedure SetzeAhnenGedcomPersonEmail(
  var ADatensatz: TAhnenGedcomPersonKontakt; const AWert: AnsiString);
begin
  ADatensatz.Ema := AWert;
  ADatensatz.EmaVorhanden := True;
end;

procedure SetzeAhnenGedcomPersonTelefon(
  var ADatensatz: TAhnenGedcomPersonKontakt; const AWert: AnsiString);
begin
  ADatensatz.Tel := AWert;
  ADatensatz.TelVorhanden := True;
end;

procedure SetzeAhnenGedcomPersonWebadresse(
  var ADatensatz: TAhnenGedcomPersonKontakt; const AWert: AnsiString);
begin
  ADatensatz.Ur := AWert;
  ADatensatz.UrVorhanden := True;
end;

procedure SchreibeAhnenGedcomPersonKontakt(AQuelle: TTable;
  const ADatensatz: TAhnenGedcomPersonKontakt);
begin
  if ADatensatz.EmaVorhanden then
    AQuelle.FieldByName('Ema').AsString := ADatensatz.Ema;
  if ADatensatz.TelVorhanden then
    AQuelle.FieldByName('Tel').AsString := ADatensatz.Tel;
  if ADatensatz.UrVorhanden then
    AQuelle.FieldByName('Ur').AsString := ADatensatz.Ur;
end;

end.
