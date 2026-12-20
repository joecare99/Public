unit AHNGedcomPersonAddressKopie;

interface

uses DBTables;

type
  TAhnenGedcomPersonAdresse = record
    Adr1, Adr2, PLZ, Ort, Adrzus: AnsiString;
    Adr1Vorhanden, Adr2Vorhanden, PLZVorhanden, OrtVorhanden,
      AdrzusVorhanden: Boolean;
  end;

procedure LeereAhnenGedcomPersonAdresse(var ADatensatz: TAhnenGedcomPersonAdresse);
function ErfasseAhnenGedcomPersonAdresszeile(
  var ADatensatz: TAhnenGedcomPersonAdresse; const AZeile: AnsiString;
  AFormat4: Boolean): Boolean;
procedure SchreibeAhnenGedcomPersonAdresse(AQuelle: TTable;
  const ADatensatz: TAhnenGedcomPersonAdresse);

implementation

uses SysUtils;

procedure LeereAhnenGedcomPersonAdresse(
  var ADatensatz: TAhnenGedcomPersonAdresse);
begin
  ADatensatz.Adr1 := '';
  ADatensatz.Adr2 := '';
  ADatensatz.PLZ := '';
  ADatensatz.Ort := '';
  ADatensatz.Adrzus := '';
  ADatensatz.Adr1Vorhanden := False;
  ADatensatz.Adr2Vorhanden := False;
  ADatensatz.PLZVorhanden := False;
  ADatensatz.OrtVorhanden := False;
  ADatensatz.AdrzusVorhanden := False;
end;

function ErfasseAhnenGedcomPersonAdresszeile(
  var ADatensatz: TAhnenGedcomPersonAdresse; const AZeile: AnsiString;
  AFormat4: Boolean): Boolean;
var
  Wert: AnsiString;
begin
  Result := True;
  if Pos('ADR1', AZeile) > 0 then
  begin
    Wert := Trim(Copy(AZeile, 7, Length(AZeile)));
    ADatensatz.Adr1 := Wert;
    ADatensatz.Adr1Vorhanden := True;
  end
  else if Pos('ADR2', AZeile) > 0 then
  begin
    Wert := Trim(Copy(AZeile, 7, Length(AZeile)));
    ADatensatz.Adr2 := Wert;
    ADatensatz.Adr2Vorhanden := True;
  end
  else if Pos('ADR3', AZeile) > 0 then
  begin
    Wert := Trim(Copy(AZeile, 7, Length(AZeile)));
    if AFormat4 then
    begin
      ADatensatz.PLZ := Wert;
      ADatensatz.PLZVorhanden := True;
    end
    else
    begin
      ADatensatz.Adrzus := Wert;
      ADatensatz.AdrzusVorhanden := True;
    end;
  end
  else if Pos('ADR4', AZeile) > 0 then
  begin
    if AFormat4 then
    begin
      ADatensatz.Ort := Trim(Copy(AZeile, 7, Length(AZeile)));
      ADatensatz.OrtVorhanden := True;
    end;
  end
  else if Pos('ADR5', AZeile) > 0 then
  begin
    if AFormat4 then
    begin
      ADatensatz.Ort := Trim(Copy(AZeile, 7, Length(AZeile)));
      ADatensatz.OrtVorhanden := True;
    end;
  end
  else if Pos('CITY', AZeile) > 0 then
  begin
    ADatensatz.Ort := Trim(Copy(AZeile, 7, Length(AZeile)));
    ADatensatz.OrtVorhanden := True;
  end
  else if Pos('POST', AZeile) > 0 then
  begin
    ADatensatz.PLZ := Trim(Copy(AZeile, 7, Length(AZeile)));
    ADatensatz.PLZVorhanden := True;
  end
  else
    Result := False;
end;

procedure SchreibeAhnenGedcomPersonAdresse(AQuelle: TTable;
  const ADatensatz: TAhnenGedcomPersonAdresse);
begin
  if ADatensatz.Adr1Vorhanden then
    AQuelle.FieldByName('Adr1').AsString := ADatensatz.Adr1;
  if ADatensatz.Adr2Vorhanden then
    AQuelle.FieldByName('Adr2').AsString := ADatensatz.Adr2;
  if ADatensatz.PLZVorhanden then
    AQuelle.FieldByName('PLZ').AsString := ADatensatz.PLZ;
  if ADatensatz.OrtVorhanden then
    AQuelle.FieldByName('Ort').AsString := ADatensatz.Ort;
  if ADatensatz.AdrzusVorhanden then
    AQuelle.FieldByName('Adrzus').AsString := ADatensatz.Adrzus;
end;

end.
