unit AHNOSBKopie;

interface

uses Classes, DB;

type
  TOSBPersonQuelle = record
    Nummer: Integer;
    Vater, Mutter, Name, Vornamen, Beruf, Geschlecht, Religion: AnsiString;
    Herkunft, Gebtag, Gebmonat, Gebjahr, Gebort, Tauftag, Taufort: AnsiString;
    Taufpat, Sttag, Stmonat, Stjahr, Stort, Todesurs: AnsiString;
    Begrtag, Begrort, Kommentar, Quelle, Sonstiges: AnsiString;
  end;

  TOSBPersonDatensatz = record
    Nummer: Integer;
    Offset: Integer;
    VaterCode, MutterCode: AnsiString;
    HatVater, HatMutter: Boolean;
    Name, Vornamen, Beruf, Geschlecht, Religion, Lebensort: AnsiString;
    Gebtag, Gebmonat, Gebjahr, Gebort, Tauftag, Taufmonat, Taufjahr: AnsiString;
    Taufort, Taufpat, Sttag, Stmonat, Stjahr, Stort, Todesurs: AnsiString;
    Begtag, Begmonat, Begjahr, Begort, KommentarZeilen: AnsiString;
    Quelle, Sonstiges, Lebt, Indj, Indm, Indt: AnsiString;
  end;

  TOSBEheDatensatz = record
    Nummer, PartnerNummer: Integer;
    PartnerCode, Tag, Monat, Jahr, Ort, Trauzeuge: AnsiString;
  end;

  TOSBImportFortschritt = procedure(AZaehler, AMaxNummer: Integer) of object;

function UCaseOSB(const AText: AnsiString): AnsiString;
function LeseOSBEhe(AQuelle: TDataSet; AIndex: Integer;
  out AEhe: TOSBEheDatensatz): Boolean;
procedure VerarbeiteOSBEhe(var AEhe: TOSBEheDatensatz; AOffset: Integer);
procedure SchreibeOSBEhe(AZiel: TDataSet; const AEhe: TOSBEheDatensatz);
procedure KopiereOSBEhe(AQuelle, AZiel: TDataSet; AIndex, AOffset: Integer);
procedure LeseOSBPerson(AQuelle: TDataSet; out APerson: TOSBPersonQuelle);
procedure VerarbeiteOSBPerson(const AQuelle: TOSBPersonQuelle;
  var APerson: TOSBPersonDatensatz; AOffset: Integer);
procedure SchreibeOSBPerson(AZiel: TDataSet; const APerson: TOSBPersonDatensatz;
  AKommentar: TStrings);
procedure KopiereOSBPerson(AQuelle, AZiel: TDataSet; AKommentar: TStrings;
  AOffset: Integer);
procedure KopiereOSBImport(AQuelle, APersonen, AEhen: TDataSet;
  AKommentar: TStrings; AOffset, AMaxNummer: Integer;
  AFortschritt: TOSBImportFortschritt);

implementation

uses SysUtils, AHNDatenSchema;

procedure KopiereOSBImport(AQuelle, APersonen, AEhen: TDataSet;
  AKommentar: TStrings; AOffset, AMaxNummer: Integer;
  AFortschritt: TOSBImportFortschritt);
var
  I, Zaehler: Integer;
begin
  Zaehler := 0;
  while not AQuelle.Eof do
  begin
    if Assigned(AFortschritt) then
      AFortschritt(Zaehler, AMaxNummer);
    KopiereOSBPerson(AQuelle, APersonen, AKommentar, AOffset);
    for I := 1 to 4 do
      KopiereOSBEhe(AQuelle, AEhen, I, AOffset);
    Inc(Zaehler);
    AQuelle.Next;
  end;
end;

function UCaseOSB(const AText: AnsiString): AnsiString;
var
  i: Integer;
  c: string;
begin
  Result := '';
  for i := 1 to Length(AText) do
  begin
    c := Copy(AText, i, 1);
    if c = Chr(228) then
      Result := Result + Chr(196)
    else if c = Chr(246) then
      Result := Result + Chr(214)
    else if c = Chr(252) then
      Result := Result + Chr(220)
    else
      Result := Result + UpperCase(c);
  end;
end;

procedure LeseOSBPerson(AQuelle: TDataSet; out APerson: TOSBPersonQuelle);
begin
  APerson.Nummer := AQuelle.FieldByName('num').AsInteger;
  APerson.Vater := AQuelle.FieldByName('vater').AsString;
  APerson.Mutter := AQuelle.FieldByName('mutter').AsString;
  APerson.Name := AQuelle.FieldByName('name').AsString;
  APerson.Vornamen := AQuelle.FieldByName('vornamen').AsString;
  APerson.Beruf := AQuelle.FieldByName('beruf').AsString;
  APerson.Geschlecht := AQuelle.FieldByName('geschlecht').AsString;
  APerson.Religion := AQuelle.FieldByName('religion').AsString;
  APerson.Herkunft := AQuelle.FieldByName('herkunft').AsString;
  APerson.Gebtag := AQuelle.FieldByName('gebtag').AsString;
  APerson.Gebmonat := AQuelle.FieldByName('gebmonat').AsString;
  APerson.Gebjahr := AQuelle.FieldByName('gebjahr').AsString;
  APerson.Gebort := AQuelle.FieldByName('gebort').AsString;
  APerson.Tauftag := AQuelle.FieldByName('tauftag').AsString;
  APerson.Taufort := AQuelle.FieldByName('taufort').AsString;
  APerson.Taufpat := AQuelle.FieldByName('taufpat').AsString;
  APerson.Sttag := AQuelle.FieldByName('sttag').AsString;
  APerson.Stmonat := AQuelle.FieldByName('stmonat').AsString;
  APerson.Stjahr := AQuelle.FieldByName('stjahr').AsString;
  APerson.Stort := AQuelle.FieldByName('stort').AsString;
  APerson.Todesurs := AQuelle.FieldByName('todesurs').AsString;
  APerson.Begrtag := AQuelle.FieldByName('begrtag').AsString;
  APerson.Begrort := AQuelle.FieldByName('begrort').AsString;
  APerson.Kommentar := AQuelle.FieldByName('kommentar').AsString;
  APerson.Quelle := AQuelle.FieldByName('quelle').AsString;
  APerson.Sonstiges := AQuelle.FieldByName('sonstiges').AsString;
end;

procedure VerarbeiteOSBPerson(const AQuelle: TOSBPersonQuelle;
  var APerson: TOSBPersonDatensatz; AOffset: Integer);
var
  Kommentar: TStringList;
  i: Integer;
begin
  APerson.Nummer := AQuelle.Nummer + AOffset;
  APerson.HatVater := AQuelle.Vater > '0';
  APerson.VaterCode := AQuelle.Vater;
  APerson.HatMutter := AQuelle.Mutter > '0';
  APerson.MutterCode := AQuelle.Mutter;
  APerson.Offset := AOffset;
  APerson.Name := AQuelle.Name;
  APerson.Vornamen := AQuelle.Vornamen;
  APerson.Beruf := AQuelle.Beruf;
  APerson.Geschlecht := LowerCase(AQuelle.Geschlecht);
  if UCaseOSB(APerson.Geschlecht) = 'F' then
    APerson.Geschlecht := 'w';
  APerson.Religion := AQuelle.Religion;
  APerson.Lebensort := AQuelle.Herkunft;
  APerson.Gebtag := AQuelle.Gebtag;
  APerson.Gebmonat := AQuelle.Gebmonat;
  APerson.Gebjahr := AQuelle.Gebjahr;
  APerson.Gebort := AQuelle.Gebort;
  APerson.Tauftag := Copy(AQuelle.Tauftag, 1, 2);
  APerson.Taufmonat := Copy(AQuelle.Tauftag, 4, 2);
  APerson.Taufjahr := Copy(AQuelle.Tauftag, 7, 4);
  APerson.Taufort := AQuelle.Taufort;
  APerson.Taufpat := AQuelle.Taufpat;
  APerson.Sttag := AQuelle.Sttag;
  APerson.Stmonat := AQuelle.Stmonat;
  APerson.Stjahr := AQuelle.Stjahr;
  APerson.Stort := AQuelle.Stort;
  APerson.Todesurs := AQuelle.Todesurs;
  APerson.Begtag := Copy(AQuelle.Begrtag, 1, 2);
  APerson.Begmonat := Copy(AQuelle.Begrtag, 4, 2);
  APerson.Begjahr := Copy(AQuelle.Begrtag, 7, 4);
  APerson.Begort := AQuelle.Begrort;
  APerson.Lebt := 'n';
  if APerson.Gebjahr <> '' then
  begin
    APerson.Indj := APerson.Gebjahr;
    APerson.Indm := APerson.Gebmonat;
    APerson.Indt := APerson.Gebtag;
  end
  else
  begin
    APerson.Indj := APerson.Taufjahr;
    APerson.Indm := APerson.Taufmonat;
    APerson.Indt := APerson.Tauftag;
  end;
  APerson.Quelle := AQuelle.Quelle;
  APerson.Sonstiges := AQuelle.Sonstiges;

  Kommentar := TStringList.Create;
  try
    Kommentar.Text := AQuelle.Kommentar;
    for i := 0 to Kommentar.Count - 1 do
      if Copy(Kommentar[i], Length(Kommentar[i]), 1) = #$EC then
        Kommentar[i] := Copy(Kommentar[i], 1, Length(Kommentar[i]) - 1);
    APerson.KommentarZeilen := Kommentar.Text;
  finally
    Kommentar.Free;
  end;
end;

procedure SchreibeOSBPerson(AZiel: TDataSet;
  const APerson: TOSBPersonDatensatz; AKommentar: TStrings);
var
  s: AnsiString;
begin
  AZiel.Append;
  AZiel.FieldByName('Nummer').AsInteger := APerson.Nummer;
  if APerson.HatVater then
    AZiel.FieldByName('Vater').AsInteger :=
      StrToInt(APerson.VaterCode) + APerson.Offset;
  if APerson.HatMutter then
    AZiel.FieldByName('Mutter').AsInteger :=
      StrToInt(APerson.MutterCode) + APerson.Offset;
  AZiel.FieldByName('Name').AsString := APerson.Name;
  AZiel.FieldByName('Vornamen').AsString := APerson.Vornamen;
  AZiel.FieldByName('Beruf').AsString := APerson.Beruf;
  AZiel.FieldByName('Geschlecht').AsString := APerson.Geschlecht;
  AZiel.FieldByName('Religion').AsString := APerson.Religion;
  AZiel.FieldByName('Lebensort').AsString := APerson.Lebensort;
  AZiel.FieldByName('Gebtag').AsString := APerson.Gebtag;
  AZiel.FieldByName('Gebmonat').AsString := APerson.Gebmonat;
  AZiel.FieldByName('Gebjahr').AsString := APerson.Gebjahr;
  AZiel.FieldByName('Gebort').AsString := APerson.Gebort;
  AZiel.FieldByName('Quelleg').AsString := '';
  AZiel.FieldByName('Tauftag').AsString := APerson.Tauftag;
  AZiel.FieldByName('Taufmonat').AsString := APerson.Taufmonat;
  AZiel.FieldByName('Taufjahr').AsString := APerson.Taufjahr;
  AZiel.FieldByName('Taufort').AsString := APerson.Taufort;
  AZiel.FieldByName('Taufpat').AsString := APerson.Taufpat;
  AZiel.FieldByName('Quellet').AsString := '';
  AZiel.FieldByName('Sttag').AsString := APerson.Sttag;
  AZiel.FieldByName('Stmonat').AsString := APerson.Stmonat;
  AZiel.FieldByName('Stjahr').AsString := APerson.Stjahr;
  AZiel.FieldByName('Stort').AsString := APerson.Stort;
  AZiel.FieldByName('Quelles').AsString := '';
  AZiel.FieldByName('Todesurs').AsString := APerson.Todesurs;
  AZiel.FieldByName('Begtag').AsString := APerson.Begtag;
  AZiel.FieldByName('Begmonat').AsString := APerson.Begmonat;
  AZiel.FieldByName('Begjahr').AsString := APerson.Begjahr;
  AZiel.FieldByName('Begort').AsString := APerson.Begort;
  AZiel.FieldByName('Quelleb').AsString := '';

  AKommentar.Clear;
  AKommentar.Text := APerson.KommentarZeilen;
  AZiel.FieldByName('Kommentar').Assign(AKommentar);
  if Trim(AZiel.FieldByName('Kommentar').AsString) <> '' then
    AZiel.FieldByName('Kommentar').AsString :=
      AZiel.FieldByName('Kommentar').AsString + #13 + #10 + #13 + #10;
  s := '';
  if APerson.Quelle <> '' then
    s := s + 'Qu.: ' + APerson.Quelle + #13 + #10;
  if APerson.Sonstiges <> '' then
    s := s + 'Bemerk.: ' + APerson.Sonstiges;
  AZiel.FieldByName('Kommentar').AsString :=
    AZiel.FieldByName('Kommentar').AsString + s;

  AZiel.FieldByName('Lebt').AsString := APerson.Lebt;
  AZiel.FieldByName('Indj').AsString := APerson.Indj;
  AZiel.FieldByName('Indm').AsString := APerson.Indm;
  AZiel.FieldByName('Indt').AsString := APerson.Indt;
  try
    AZiel.Post;
  except
  end;
end;

procedure KopiereOSBPerson(AQuelle, AZiel: TDataSet; AKommentar: TStrings;
  AOffset: Integer);
var
  Quelle: TOSBPersonQuelle;
  Person: TOSBPersonDatensatz;
begin
  LeseOSBPerson(AQuelle, Quelle);
  VerarbeiteOSBPerson(Quelle, Person, AOffset);
  SchreibeOSBPerson(AZiel, Person, AKommentar);
end;

function LeseOSBEhe(AQuelle: TDataSet; AIndex: Integer;
  out AEhe: TOSBEheDatensatz): Boolean;
var
  Suffix: string;
begin
  AEhe.PartnerCode := Copy(AQuelle.FieldByName('ehen').AsString,
    (AIndex - 1) * 6 + 1, 5);
  Result := AEhe.PartnerCode > '00000';
  if not Result then Exit;

  Suffix := IntToStr(AIndex);
  AEhe.Nummer := AQuelle.FieldByName('num').AsInteger;
  AEhe.Tag := AQuelle.FieldByName('htag' + Suffix).AsString;
  AEhe.Monat := AQuelle.FieldByName('hmonat' + Suffix).AsString;
  AEhe.Jahr := AQuelle.FieldByName('hjahr' + Suffix).AsString;
  AEhe.Ort := AQuelle.FieldByName('hort' + Suffix).AsString;
  AEhe.Trauzeuge := AQuelle.FieldByName('trauz' + Suffix).AsString;
end;

procedure VerarbeiteOSBEhe(var AEhe: TOSBEheDatensatz; AOffset: Integer);
begin
  AEhe.Nummer := AEhe.Nummer + AOffset;
  AEhe.PartnerNummer := StrToInt(AEhe.PartnerCode) + AOffset;
end;

procedure SchreibeOSBEhe(AZiel: TDataSet; const AEhe: TOSBEheDatensatz);
begin
  AZiel.Append;
  AZiel.FieldByName('Nummer').AsInteger := AEhe.Nummer;
  AZiel.FieldByName('Epnum').AsInteger := AEhe.PartnerNummer;
  AZiel.FieldByName('Htag').AsString := AEhe.Tag;
  AZiel.FieldByName('Hmonat').AsString := AEhe.Monat;
  AZiel.FieldByName('Hjahr').AsString := AEhe.Jahr;
  AZiel.FieldByName('Hort').AsString := AEhe.Ort;
  AZiel.FieldByName('Hqu').AsString := '';
  AZiel.FieldByName('Trauz').AsString := AEhe.Trauzeuge;
  AZiel.FieldByName('Verbind').AsString := DSEheVerbindungEheschliessung;
  if AZiel.FieldByName('Hjahr').AsString <> '' then
  begin
    AZiel.FieldByName('Indj').AsString := AZiel.FieldByName('Hjahr').AsString;
    AZiel.FieldByName('Indm').AsString := AZiel.FieldByName('Hmonat').AsString;
  end
  else
  begin
    AZiel.FieldByName('Indj').AsString := AZiel.FieldByName('Sajahr').AsString;
    AZiel.FieldByName('Indm').AsString := AZiel.FieldByName('Samonat').AsString;
  end;
  try
    AZiel.Post;
  except
  end;
end;

procedure KopiereOSBEhe(AQuelle, AZiel: TDataSet; AIndex, AOffset: Integer);
var
  Ehe: TOSBEheDatensatz;
begin
  if LeseOSBEhe(AQuelle, AIndex, Ehe) then
  begin
    VerarbeiteOSBEhe(Ehe, AOffset);
    SchreibeOSBEhe(AZiel, Ehe);
  end;
end;

end.
