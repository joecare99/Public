unit AHNGedcomExtendedLocationKopie;

interface

uses DB;

type
  TAhnenGedcomErweiterterOrt = record
    Ort: AnsiString;
    HatLkr, HatLand, HatPLZ, HatAbk, HatBland, HatMaid: Boolean;
    Lkr, Land, PLZ, Abk, Bland, Maid: AnsiString;
  end;

procedure LeseAhnenGedcomOrtsangabe(
  var ADatensatz: TAhnenGedcomErweiterterOrt; const AZeile: AnsiString);
procedure SchreibeAhnenGedcomErweitertenOrt(AZiel: TDataSet;
  const ADatensatz: TAhnenGedcomErweiterterOrt);

implementation

uses AHNDatenmodul;
procedure LeseAhnenGedcomOrtsangabe(
  var ADatensatz: TAhnenGedcomErweiterterOrt; const AZeile: AnsiString);
begin
  if Pos('1 _FCNTY', AZeile) > 0 then
  begin
    ADatensatz.HatLkr := True;
    ADatensatz.Lkr := Copy(AZeile, 10, Length(AZeile));
  end;
  if Pos('1 _FCTRY', AZeile) > 0 then
  begin
    ADatensatz.HatLand := True;
    ADatensatz.Land := Copy(AZeile, 10, Length(AZeile));
  end;
  if Pos('1 POST', AZeile) > 0 then
  begin
    ADatensatz.HatPLZ := True;
    ADatensatz.PLZ := Copy(AZeile, 8, Length(AZeile));
  end;
  if Pos('1 _ABBR', AZeile) > 0 then
  begin
    ADatensatz.HatAbk := True;
    ADatensatz.Abk := Copy(AZeile, 9, Length(AZeile));
  end;
  if Pos('1 _FSTAE', AZeile) > 0 then
  begin
    ADatensatz.HatBland := True;
    ADatensatz.Bland := Copy(AZeile, 10, Length(AZeile));
  end;
  if Pos('1 _GOV', AZeile) > 0 then
  begin
    ADatensatz.HatMaid := True;
    ADatensatz.Maid := Copy(AZeile, 17, Length(AZeile));
  end;
end;

procedure SchreibeAhnenGedcomErweitertenOrt(AZiel: TDataSet;
  const ADatensatz: TAhnenGedcomErweiterterOrt);
begin
  if TDataModule2.DataSetFindKey(AZiel, [ADatensatz.Ort]) then
    AZiel.Edit
  else
    AZiel.Append;
  AZiel.FieldByName('Ort').AsString := ADatensatz.Ort;
  if ADatensatz.HatLkr then
    AZiel.FieldByName('Lkr').AsString := ADatensatz.Lkr;
  if ADatensatz.HatLand then
    AZiel.FieldByName('Land').AsString := ADatensatz.Land;
  if ADatensatz.HatPLZ then
    AZiel.FieldByName('PLZ').AsString := ADatensatz.PLZ;
  if ADatensatz.HatAbk then
    AZiel.FieldByName('Abk').AsString := ADatensatz.Abk;
  if ADatensatz.HatBland then
    AZiel.FieldByName('Bland').AsString := ADatensatz.Bland;
  if ADatensatz.HatMaid then
    AZiel.FieldByName('Maid').AsString := ADatensatz.Maid;
  AZiel.Post;
end;

end.
