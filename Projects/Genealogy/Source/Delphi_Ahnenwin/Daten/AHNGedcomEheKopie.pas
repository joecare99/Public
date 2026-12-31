unit AHNGedcomEheKopie;

interface

uses DB;

type
  TAhnenGedcomEhe = record
    Ehemann, Ehefrau, RelN, Verheiratet: Integer;
    Datum1, Ort1, Zeuge1, Datum2, Ort2, Zeuge2: AnsiString;
    ScheidungDatum, ScheidungOrt: AnsiString;
    Quelle1, Quelle2, ScheidungQuelle: AnsiString;
    Tag1, Monat1, Jahr1, Tag2, Monat2, Jahr2: AnsiString;
    ScheidungTag, ScheidungMonat, ScheidungJahr: AnsiString;
    HatDatum1, HatOrt1, HatZeuge1: Boolean;
    HatDatum2, HatOrt2, HatZeuge2: Boolean;
    HatScheidungDatum, HatScheidungOrt: Boolean;
  end;

  TAhnenGedcomDatumParser = procedure(const AText: AnsiString;
    out ATag, AMonat, AJahr: AnsiString);
  TAhnenGedcomQuellenAufloeser = function(
    const AReferenz: AnsiString): AnsiString;

procedure VerarbeiteAhnenGedcomEhe(var AEhe: TAhnenGedcomEhe;
  ADatumParser: TAhnenGedcomDatumParser);
procedure SchreibeAhnenGedcomEhepaar(AZiel: TDataSet;
  const AEhe: TAhnenGedcomEhe;
  AQuellenAufloeser: TAhnenGedcomQuellenAufloeser);

implementation

uses SysUtils, AHNEheDaten, AHNDatenmodul;

procedure ZerlegeDatum(const AText: AnsiString;
  ADatumParser: TAhnenGedcomDatumParser;
  out ATag, AMonat, AJahr: AnsiString);
var
  Datum: AnsiString;
begin
  if Pos(',', AText) > 0 then
    Datum := Copy(AText, 8, Pos(',', AText) - 8)
  else
    Datum := Copy(AText, 8, Length(TrimRight(AText)));
  ADatumParser(Datum, ATag, AMonat, AJahr);
end;

procedure VerarbeiteAhnenGedcomEhe(var AEhe: TAhnenGedcomEhe;
  ADatumParser: TAhnenGedcomDatumParser);
begin
  AEhe.HatDatum1 := Length(Trim(AEhe.Datum1)) > 0;
  if AEhe.HatDatum1 then
    ZerlegeDatum(AEhe.Datum1, ADatumParser, AEhe.Tag1,
      AEhe.Monat1, AEhe.Jahr1)
  else
  begin
    AEhe.Tag1 := '';
    AEhe.Monat1 := '';
    AEhe.Jahr1 := '';
  end;

  AEhe.HatDatum2 := Length(Trim(AEhe.Datum2)) > 0;
  if AEhe.HatDatum2 then
    ZerlegeDatum(AEhe.Datum2, ADatumParser, AEhe.Tag2,
      AEhe.Monat2, AEhe.Jahr2)
  else
  begin
    AEhe.Tag2 := '';
    AEhe.Monat2 := '';
    AEhe.Jahr2 := '';
  end;

  AEhe.HatScheidungDatum := Length(Trim(AEhe.ScheidungDatum)) > 0;
  if AEhe.HatScheidungDatum then
    ZerlegeDatum(AEhe.ScheidungDatum, ADatumParser, AEhe.ScheidungTag,
      AEhe.ScheidungMonat, AEhe.ScheidungJahr)
  else
  begin
    AEhe.ScheidungTag := '';
    AEhe.ScheidungMonat := '';
    AEhe.ScheidungJahr := '';
  end;

  AEhe.HatOrt1 := Length(Trim(AEhe.Ort1)) > 0;
  if AEhe.HatOrt1 then
    if Pos(',', AEhe.Ort1) > 0 then
      AEhe.Ort1 := Copy(AEhe.Ort1, 8, Pos(',', AEhe.Ort1) - 8)
    else
      AEhe.Ort1 := Copy(AEhe.Ort1, 8, Length(AEhe.Ort1));

  AEhe.HatOrt2 := Length(Trim(AEhe.Ort2)) > 0;
  if AEhe.HatOrt2 then
    if Pos(',', AEhe.Ort2) > 0 then
      AEhe.Ort2 := Copy(AEhe.Ort2, 8, Pos(',', AEhe.Ort2) - 8)
    else
      AEhe.Ort2 := Copy(AEhe.Ort2, 8, Length(AEhe.Ort2));

  AEhe.HatScheidungOrt := Length(Trim(AEhe.ScheidungOrt)) > 0;
  if AEhe.HatScheidungOrt then
    if Pos(',', AEhe.ScheidungOrt) > 0 then
      AEhe.ScheidungOrt :=
        Copy(AEhe.ScheidungOrt, 8, Pos(',', AEhe.ScheidungOrt) - 8)
    else
      AEhe.ScheidungOrt :=
        Copy(AEhe.ScheidungOrt, 8, Length(AEhe.ScheidungOrt));

  AEhe.HatZeuge1 := Length(Trim(AEhe.Zeuge1)) > 0;
  if AEhe.HatZeuge1 then
    AEhe.Zeuge1 := Copy(AEhe.Zeuge1, 9, Length(AEhe.Zeuge1));

  AEhe.HatZeuge2 := Length(Trim(AEhe.Zeuge2)) > 0;
  if AEhe.HatZeuge2 then
    AEhe.Zeuge2 := Copy(AEhe.Zeuge2, 9, Length(AEhe.Zeuge2));

  if Pos('2 SOUR @', AEhe.Quelle1) > 0 then
    AEhe.Quelle1 := Trim(Copy(AEhe.Quelle1, 8, Length(AEhe.Quelle1)))
  else
    AEhe.Quelle1 := '';
  if Pos('2 SOUR @', AEhe.Quelle2) > 0 then
    AEhe.Quelle2 := Trim(Copy(AEhe.Quelle2, 8, Length(AEhe.Quelle2)))
  else
    AEhe.Quelle2 := '';
  if Pos('2 SOUR @', AEhe.ScheidungQuelle) > 0 then
    AEhe.ScheidungQuelle :=
      Trim(Copy(AEhe.ScheidungQuelle, 8, Length(AEhe.ScheidungQuelle)))
  else
    AEhe.ScheidungQuelle := '';
end;

procedure SchreibeQuellenfeld(AZiel: TDataSet; const AFeld: string;
  const AReferenz: AnsiString;
  AQuellenAufloeser: TAhnenGedcomQuellenAufloeser);
var
  Text: AnsiString;
begin
  if AReferenz = '' then Exit;
  Text := AQuellenAufloeser(AReferenz);
  if Pos(Text, AZiel.FieldByName(AFeld).AsString) <> 0 then Exit;

  AZiel.Edit;
  if Length(Trim(AZiel.FieldByName(AFeld).AsString)) > 0 then
    AZiel.FieldByName(AFeld).AsString :=
      Trim(AZiel.FieldByName(AFeld).AsString + '; ' + Text)
  else
    AZiel.FieldByName(AFeld).AsString := Text;
end;

procedure SchreibeAhnenGedcomEhe(AZiel: TDataSet; ANummer,
  APartnerNummer: Integer; const AEhe: TAhnenGedcomEhe;
  AQuellenAufloeser: TAhnenGedcomQuellenAufloeser;
  ASchreibeQuellen: Boolean);
begin
  if not TDataModule2.DataSetFindKey(AZiel, [ANummer]) then
  begin
    AZiel.Append;
    AZiel.FieldByName('Nummer').AsInteger := ANummer;
    AZiel.FieldByName('Epnum').AsInteger := APartnerNummer;
  end;
  AZiel.Edit;

  if AEhe.Verheiratet = 1 then
    AZiel.FieldByName('Verbind').AsString := EheVerbindungEheschliessung
  else if AEhe.Verheiratet = 0 then
    AZiel.FieldByName('Verbind').AsString := EheVerbindungAndere;

  if AEhe.HatDatum1 then
  begin
    AZiel.FieldByName('Htag').AsString := AEhe.Tag1;
    AZiel.FieldByName('Hmonat').AsString := AEhe.Monat1;
    AZiel.FieldByName('Hjahr').AsString := AEhe.Jahr1;
  end;
  if AEhe.HatDatum2 then
  begin
    AZiel.FieldByName('Satag').AsString := AEhe.Tag2;
    AZiel.FieldByName('Samonat').AsString := AEhe.Monat2;
    AZiel.FieldByName('Sajahr').AsString := AEhe.Jahr2;
  end;
  if AEhe.HatScheidungDatum then
  begin
    AZiel.FieldByName('Schtag').AsString := AEhe.ScheidungTag;
    AZiel.FieldByName('Schmonat').AsString := AEhe.ScheidungMonat;
    AZiel.FieldByName('Schjahr').AsString := AEhe.ScheidungJahr;
  end;
  if AEhe.HatOrt1 then AZiel.FieldByName('Hort').AsString := AEhe.Ort1;
  if AEhe.HatOrt2 then AZiel.FieldByName('Saort').AsString := AEhe.Ort2;
  if AEhe.HatScheidungOrt then
    AZiel.FieldByName('Schort').AsString := AEhe.ScheidungOrt;
  if AEhe.HatZeuge1 then
    AZiel.FieldByName('Trauz').AsString := AEhe.Zeuge1;
  if AEhe.HatZeuge2 then
    AZiel.FieldByName('Satrauz').AsString := AEhe.Zeuge2;

  if ASchreibeQuellen then
  begin
    SchreibeQuellenfeld(AZiel, 'Hqu', AEhe.Quelle1, AQuellenAufloeser);
    SchreibeQuellenfeld(AZiel, 'Saqu', AEhe.Quelle2, AQuellenAufloeser);
    SchreibeQuellenfeld(AZiel, 'Schqu', AEhe.ScheidungQuelle,
      AQuellenAufloeser);
  end;
  AZiel.Post;
end;

procedure SchreibeAhnenGedcomEhepaar(AZiel: TDataSet;
  const AEhe: TAhnenGedcomEhe;
  AQuellenAufloeser: TAhnenGedcomQuellenAufloeser);
begin
  SchreibeAhnenGedcomEhe(AZiel, AEhe.Ehemann, AEhe.Ehefrau, AEhe,
    AQuellenAufloeser, True);
  SchreibeAhnenGedcomEhe(AZiel, AEhe.Ehefrau, AEhe.Ehemann, AEhe,
    AQuellenAufloeser, False);
end;

end.
