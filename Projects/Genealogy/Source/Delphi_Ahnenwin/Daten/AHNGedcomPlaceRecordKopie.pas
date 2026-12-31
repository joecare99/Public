unit AHNGedcomPlaceRecordKopie;

interface

uses DB;

type
  TAhnenGedcomReferenzortDatensatz = record
    Ort: AnsiString;
    Neu: Boolean;
    HatAbk, HatBg, HatLg, HatBland, HatLand: Boolean;
    HatLkr, HatPLZ, HatMaid, HatGov: Boolean;
    Abk, Bg, Lg, Bland, Land, Lkr, PLZ, Maid, Gov: AnsiString;
  end;

procedure BeginneAhnenGedcomReferenzort(AQuelle: TDataSet;
  const AOrt: AnsiString; var ADatensatz: TAhnenGedcomReferenzortDatensatz);
procedure LeseAhnenGedcomReferenzortzeile(
  var ADatensatz: TAhnenGedcomReferenzortDatensatz;
  const AZeile: AnsiString);
procedure SchreibeAhnenGedcomReferenzort(AQuelle: TDataSet;
  const ADatensatz: TAhnenGedcomReferenzortDatensatz);

implementation

uses AHNDatenmodul;
procedure BeginneAhnenGedcomReferenzort(AQuelle: TDataSet;
  const AOrt: AnsiString; var ADatensatz: TAhnenGedcomReferenzortDatensatz);
begin
  ADatensatz.Ort := AOrt;
  ADatensatz.HatAbk := False;
  ADatensatz.HatBg := False;
  ADatensatz.HatLg := False;
  ADatensatz.HatBland := False;
  ADatensatz.HatLand := False;
  ADatensatz.HatLkr := False;
  ADatensatz.HatPLZ := False;
  ADatensatz.HatMaid := False;
  ADatensatz.HatGov := False;
  ADatensatz.Abk := '';
  ADatensatz.Bg := '';
  ADatensatz.Lg := '';
  ADatensatz.Bland := '';
  ADatensatz.Land := '';
  ADatensatz.Lkr := '';
  ADatensatz.PLZ := '';
  ADatensatz.Maid := '';
  ADatensatz.Gov := '';

  ADatensatz.Neu := not TDataModule2.DataSetFindKey(AQuelle, [AOrt]);
  if not ADatensatz.Neu then
  begin
    ADatensatz.Abk := AQuelle.FieldByName('Abk').AsString;
    ADatensatz.Bg := AQuelle.FieldByName('Bg').AsString;
    ADatensatz.Lg := AQuelle.FieldByName('Lg').AsString;
    ADatensatz.Bland := AQuelle.FieldByName('Bland').AsString;
    ADatensatz.Land := AQuelle.FieldByName('Land').AsString;
    ADatensatz.Lkr := AQuelle.FieldByName('Lkr').AsString;
    ADatensatz.PLZ := AQuelle.FieldByName('PLZ').AsString;
    ADatensatz.Maid := AQuelle.FieldByName('Maid').AsString;
    ADatensatz.Gov := AQuelle.FieldByName('Gov').AsString;
  end;
end;

procedure LeseAhnenGedcomReferenzortzeile(
  var ADatensatz: TAhnenGedcomReferenzortDatensatz;
  const AZeile: AnsiString);
begin
  if Pos('1 _ABBR', AZeile) > 0 then
  begin
    ADatensatz.Abk := Copy(AZeile, 9, Length(AZeile));
    ADatensatz.HatAbk := True;
  end
  else if Pos('2 LATI', AZeile) > 0 then
  begin
    ADatensatz.Bg := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatBg := True;
  end
  else if Pos('2 LONG', AZeile) > 0 then
  begin
    ADatensatz.Lg := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatLg := True;
  end
  else if Pos('1 _FSTAE', AZeile) > 0 then
  begin
    ADatensatz.Bland := Copy(AZeile, 10, Length(AZeile));
    ADatensatz.HatBland := True;
  end
  else if Pos('1 _FCTRY', AZeile) > 0 then
  begin
    ADatensatz.Land := Copy(AZeile, 10, Length(AZeile));
    ADatensatz.HatLand := True;
  end
  else if Pos('1 _FCNTY', AZeile) > 0 then
  begin
    ADatensatz.Lkr := Copy(AZeile, 10, Length(AZeile));
    ADatensatz.HatLkr := True;
  end
  else if Pos('1 _POST', AZeile) > 0 then
  begin
    ADatensatz.PLZ := Copy(AZeile, 9, Length(AZeile));
    ADatensatz.HatPLZ := True;
  end
  else if Pos('1 _FPOST', AZeile) > 0 then
  begin
    ADatensatz.PLZ := Copy(AZeile, 10, Length(AZeile));
    ADatensatz.HatPLZ := True;
  end
  else if Pos('1 POST', AZeile) > 0 then
  begin
    ADatensatz.PLZ := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatPLZ := True;
  end
  else if Pos('1 _MAIDENHEAD', AZeile) > 0 then
  begin
    ADatensatz.Maid := Copy(AZeile, 15, Length(AZeile));
    ADatensatz.HatMaid := True;
  end
  else if Pos('1 _GOV', AZeile) > 0 then
  begin
    ADatensatz.Gov := Copy(AZeile, 8, Length(AZeile));
    ADatensatz.HatGov := True;
  end;
end;

procedure SchreibeAhnenGedcomReferenzort(AQuelle: TDataSet;
  const ADatensatz: TAhnenGedcomReferenzortDatensatz);
var
  Vorhanden: Boolean;
begin
  if not (ADatensatz.Neu or ADatensatz.HatAbk or ADatensatz.HatBg or
    ADatensatz.HatLg or ADatensatz.HatBland or ADatensatz.HatLand or
    ADatensatz.HatLkr or ADatensatz.HatPLZ or ADatensatz.HatMaid or
    ADatensatz.HatGov) then
    Exit;

  Vorhanden := TDataModule2.DataSetFindKey(AQuelle, [ADatensatz.Ort]);
  if Vorhanden then
    AQuelle.Edit
  else
  begin
    AQuelle.Append;
    AQuelle.FieldByName('Ort').AsString := ADatensatz.Ort;
  end;
  if ADatensatz.HatAbk then
    AQuelle.FieldByName('Abk').AsString := ADatensatz.Abk;
  if ADatensatz.HatBg then
    AQuelle.FieldByName('Bg').AsString := ADatensatz.Bg;
  if ADatensatz.HatLg then
    AQuelle.FieldByName('Lg').AsString := ADatensatz.Lg;
  if ADatensatz.HatBland then
    AQuelle.FieldByName('Bland').AsString := ADatensatz.Bland;
  if ADatensatz.HatLand then
    AQuelle.FieldByName('Land').AsString := ADatensatz.Land;
  if ADatensatz.HatLkr then
    AQuelle.FieldByName('Lkr').AsString := ADatensatz.Lkr;
  if ADatensatz.HatPLZ then
    AQuelle.FieldByName('PLZ').AsString := ADatensatz.PLZ;
  if ADatensatz.HatMaid then
    AQuelle.FieldByName('Maid').AsString := ADatensatz.Maid;
  if ADatensatz.HatGov then
    AQuelle.FieldByName('Gov').AsString := ADatensatz.Gov;
  AQuelle.Post;
end;

end.
