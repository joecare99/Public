unit AHNGedcomSourceTitleRecordKopie;

interface

uses SysUtils, DB;

type
  TAhnenGedcomQuellentitelDatensatz = record
    Titel: AnsiString;
    Neu: Boolean;
    HatAbk, HatEreig, HatVon, HatBis, HatStandort: Boolean;
    HatPubl, HatBestand, HatBem, HatMed: Boolean;
    Abk, Ereig, Von, Bis, Standort, Publ, Bestand, Bem, Med: AnsiString;
  end;

procedure BeginneAhnenGedcomQuellentitel(AQuelle: TDataSet;
  const ATitel: AnsiString; var ADatensatz: TAhnenGedcomQuellentitelDatensatz);
procedure LeseAhnenGedcomQuellentitelzeile(
  var ADatensatz: TAhnenGedcomQuellentitelDatensatz;
  const AZeile: AnsiString);
procedure SchreibeAhnenGedcomQuellentitel(AQuelle: TDataSet;
  const ADatensatz: TAhnenGedcomQuellentitelDatensatz);

implementation

uses AHNDatenmodul;
procedure BeginneAhnenGedcomQuellentitel(AQuelle: TDataSet;
  const ATitel: AnsiString; var ADatensatz: TAhnenGedcomQuellentitelDatensatz);
begin
  ADatensatz.Titel := ATitel;
  ADatensatz.HatAbk := False;
  ADatensatz.HatEreig := False;
  ADatensatz.HatVon := False;
  ADatensatz.HatBis := False;
  ADatensatz.HatStandort := False;
  ADatensatz.HatPubl := False;
  ADatensatz.HatBestand := False;
  ADatensatz.HatBem := False;
  ADatensatz.HatMed := False;
  ADatensatz.Abk := '';
  ADatensatz.Ereig := '';
  ADatensatz.Von := '';
  ADatensatz.Bis := '';
  ADatensatz.Standort := '';
  ADatensatz.Publ := '';
  ADatensatz.Bestand := '';
  ADatensatz.Bem := '';
  ADatensatz.Med := '';

  ADatensatz.Neu := not TDataModule2.DataSetFindKey(AQuelle, [ATitel]);
  if not ADatensatz.Neu then
  begin
    ADatensatz.Abk := AQuelle.FieldByName('Abk').AsString;
    ADatensatz.Ereig := AQuelle.FieldByName('Ereig').AsString;
    ADatensatz.Von := AQuelle.FieldByName('Von').AsString;
    ADatensatz.Bis := AQuelle.FieldByName('Bis').AsString;
    ADatensatz.Standort := AQuelle.FieldByName('Standort').AsString;
    ADatensatz.Publ := AQuelle.FieldByName('Publ').AsString;
    ADatensatz.Bestand := AQuelle.FieldByName('Bestand').AsString;
    ADatensatz.Bem := AQuelle.FieldByName('Bem').AsString;
    ADatensatz.Med := AQuelle.FieldByName('Med').AsString;
  end;
end;

procedure LeseAhnenGedcomQuellentitelzeile(
  var ADatensatz: TAhnenGedcomQuellentitelDatensatz;
  const AZeile: AnsiString);
begin
  if Pos('1 ABBR', AZeile) > 0 then
  begin
    ADatensatz.Abk := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatAbk := True;
  end
  else if Pos('2 EVEN', AZeile) > 0 then
  begin
    ADatensatz.Ereig := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatEreig := True;
  end
  else if Pos('3 DATE', AZeile) > 0 then
  begin
    if Pos('FROM', AZeile) > 0 then
    begin
      if Pos('TO', AZeile) > 0 then
      begin
        ADatensatz.Von := Copy(AZeile, 13, Pos('TO', AZeile) - 13);
        ADatensatz.HatVon := True;
      end
      else
      begin
        ADatensatz.Von := Copy(AZeile, 13, Length(AZeile));
        ADatensatz.HatVon := True;
      end;
    end;
    if Pos('TO', AZeile) > 0 then
    begin
      ADatensatz.Bis := Copy(AZeile, Pos('TO', AZeile) + 3,
        Length(AZeile));
      ADatensatz.HatBis := True;
    end;
  end
  else if Pos('3 PLAC', AZeile) > 0 then
  begin
    ADatensatz.Standort := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatStandort := True;
  end
  else if Pos('1 PUBL', AZeile) > 0 then
  begin
    ADatensatz.Publ := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatPubl := True;
  end
  else if Pos('2 CALN', AZeile) > 0 then
  begin
    ADatensatz.Bestand := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatBestand := True;
  end
  else if Pos('2 NOTE', AZeile) > 0 then
  begin
    ADatensatz.Bem := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatBem := True;
  end
  else if Pos('3 CONC', AZeile) > 0 then
  begin
    ADatensatz.Bem := ADatensatz.Bem +
      Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatBem := True;
  end
  else if Pos('3 CONT', AZeile) > 0 then
  begin
    ADatensatz.Bem := ADatensatz.Bem + #13 + #10 +
      Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatBem := True;
  end
  else if Pos('3 MEDI', AZeile) > 0 then
  begin
    ADatensatz.Med := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatMed := True;
  end
  else if Pos('AUTH', AZeile) > 0 then
  begin
    if Trim(ADatensatz.Bem) = '' then
      ADatensatz.Bem := Copy(AZeile, 8, Length(AZeile))
    else
      ADatensatz.Bem := ADatensatz.Bem + #13 + #10 +
        Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatBem := True;
  end;
end;

procedure SchreibeAhnenGedcomQuellentitel(AQuelle: TDataSet;
  const ADatensatz: TAhnenGedcomQuellentitelDatensatz);
var
  Vorhanden: Boolean;
begin
  if not (ADatensatz.Neu or ADatensatz.HatAbk or ADatensatz.HatEreig or
    ADatensatz.HatVon or ADatensatz.HatBis or ADatensatz.HatStandort or
    ADatensatz.HatPubl or ADatensatz.HatBestand or ADatensatz.HatBem or
    ADatensatz.HatMed) then
    Exit;

  Vorhanden := TDataModule2.DataSetFindKey(AQuelle, [ADatensatz.Titel]);
  if Vorhanden then
    AQuelle.Edit
  else
  begin
    AQuelle.Append;
    AQuelle.FieldByName('Titel').AsString := ADatensatz.Titel;
  end;
  if ADatensatz.HatAbk then
    AQuelle.FieldByName('Abk').AsString := ADatensatz.Abk;
  if ADatensatz.HatEreig then
    AQuelle.FieldByName('Ereig').AsString := ADatensatz.Ereig;
  if ADatensatz.HatVon then
    AQuelle.FieldByName('Von').AsString := ADatensatz.Von;
  if ADatensatz.HatBis then
    AQuelle.FieldByName('Bis').AsString := ADatensatz.Bis;
  if ADatensatz.HatStandort then
    AQuelle.FieldByName('Standort').AsString := ADatensatz.Standort;
  if ADatensatz.HatPubl then
    AQuelle.FieldByName('Publ').AsString := ADatensatz.Publ;
  if ADatensatz.HatBestand then
    AQuelle.FieldByName('Bestand').AsString := ADatensatz.Bestand;
  if ADatensatz.HatBem then
    AQuelle.FieldByName('Bem').AsString := ADatensatz.Bem;
  if ADatensatz.HatMed then
    AQuelle.FieldByName('Med').AsString := ADatensatz.Med;
  AQuelle.Post;
end;

end.
