unit AHNAhnenDOSKopie;

interface

uses Classes, DB;

type
  TAhnenDOSFeld = (adCode, adName, adVornamen, adGeschlecht, adReligion,
    adBeruf, adLebensorte, adGebtag, adGebmonat, adGebjahr, adGebort,
    adTauftag, adTaufort, adTaufpat, adHtag1, adHmonat1, adHjahr1,
    adHort1, adTrauz1, adHtag2, adHmonat2, adHjahr2, adHort2, adTrauz2,
    adHtag3, adHmonat3, adHjahr3, adHort3, adTrauz3, adSttag, adStmonat,
    adStjahr, adStort, adStalter, adTodesurs, adBegrtag, adBegrort,
    adQuelle, adSonstiges, adKommentar, adTx);

  TAhnenDOSDatensatz = record
    Nummer: Integer;
    Texte: array[TAhnenDOSFeld] of AnsiString;
  end;

  TAhnenDOSEhe = record
    Nummer, PartnerNummer: Integer;
    PartnerCode, Tag, Monat, Jahr, Ort, Trauzeuge: AnsiString;
  end;

  TAhnenDOSPerson = record
    Nummer, Offset: Integer;
    VaterCode, MutterCode: AnsiString;
    HatVater, HatMutter: Boolean;
    Name, Vornamen, Beruf, Geschlecht, Religion, Lebensort: AnsiString;
    Gebtag, Gebmonat, Gebjahr, Gebort, Tauftag, Taufmonat, Taufjahr: AnsiString;
    Taufort, Taufpat, Sttag, Stmonat, Stjahr, Stort, Todesurs: AnsiString;
    Begtag, Begmonat, Begjahr, Begort, KommentarZeilen: AnsiString;
    Quelle, Sonstiges, Lebt, Indj, Indm, Indt: AnsiString;
  end;

  TOnAhnenDOSPersonKommentar = procedure(const AText: AnsiString) of object;
  TAhnenDOSImportFortschritt = procedure(AZaehler, AMaxNummer: Integer) of object;

procedure LeseAhnenDOSDatensatz(AQuelle: TDataSet;
  out ADatensatz: TAhnenDOSDatensatz);
procedure VerarbeiteAhnenDOSDatensatz(var ADatensatz: TAhnenDOSDatensatz);
procedure SchreibeAhnenDOSDatensatz(AZiel: TDataSet;
  const ADatensatz: TAhnenDOSDatensatz);
procedure KopiereAhnenDOSDatensatz(AQuelle, AZiel: TDataSet);
procedure VerarbeiteAhnenDOSPerson(const AQuelle: TAhnenDOSDatensatz;
  var APerson: TAhnenDOSPerson; AOffset: Integer);
procedure SchreibeAhnenDOSPerson(AZiel: TDataSet;
  const APerson: TAhnenDOSPerson; AKommentar: TStrings;
  AOnKommentar: TOnAhnenDOSPersonKommentar);
procedure KopiereAhnenDOSPerson(AQuelle, AZiel: TDataSet;
  AKommentar: TStrings; AOffset: Integer;
  AOnKommentar: TOnAhnenDOSPersonKommentar);
function LeseAhnenDOSEhe(AQuelle: TDataSet; AIndex: Integer;
  out AEhe: TAhnenDOSEhe): Boolean;
procedure VerarbeiteAhnenDOSEhe(var AEhe: TAhnenDOSEhe; AOffset: Integer);
procedure SchreibeAhnenDOSEhe(AZiel: TDataSet; const AEhe: TAhnenDOSEhe);
procedure KopiereAhnenDOSEhe(AQuelle, AZiel: TDataSet; AIndex, AOffset: Integer);
procedure KopiereAhnenDOSQuelle(AQuelle, AZiel: TDataSet);
procedure KopiereAhnenDOSImport(AQuelle, APersonen, AEhen: TDataSet;
  AKommentar: TStrings; AOffset, AMaxNummer: Integer;
  AFortschritt: TAhnenDOSImportFortschritt;
  AOnKommentar: TOnAhnenDOSPersonKommentar);

implementation

uses Windows, SysUtils, AHNZeichenHelfer, AHNDatenSchema;

procedure KopiereAhnenDOSQuelle(AQuelle, AZiel: TDataSet);
begin
  while not AQuelle.Eof do
  begin
    KopiereAhnenDOSDatensatz(AQuelle, AZiel);
    AQuelle.Next;
  end;
end;

procedure KopiereAhnenDOSImport(AQuelle, APersonen, AEhen: TDataSet;
  AKommentar: TStrings; AOffset, AMaxNummer: Integer;
  AFortschritt: TAhnenDOSImportFortschritt;
  AOnKommentar: TOnAhnenDOSPersonKommentar);
var
  I, Zaehler: Integer;
begin
  Zaehler := 0;
  while not AQuelle.Eof do
  begin
    if Assigned(AFortschritt) then
      AFortschritt(Zaehler, AMaxNummer);
    KopiereAhnenDOSPerson(AQuelle, APersonen, AKommentar, AOffset, AOnKommentar);
    for I := 1 to 3 do
      KopiereAhnenDOSEhe(AQuelle, AEhen, I, AOffset);
    Inc(Zaehler);
    AQuelle.Next;
  end;
end;

const
  Feldnamen: array[TAhnenDOSFeld] of string = (
    'code', 'name', 'vornamen', 'geschlecht', 'religion', 'beruf',
    'lebensorte', 'gebtag', 'gebmonat', 'gebjahr', 'gebort', 'tauftag',
    'taufort', 'taufpat', 'htag1', 'hmonat1', 'hjahr1', 'hort1', 'trauz1',
    'htag2', 'hmonat2', 'hjahr2', 'hort2', 'trauz2', 'htag3', 'hmonat3',
    'hjahr3', 'hort3', 'trauz3', 'sttag', 'stmonat', 'stjahr', 'stort',
    'stalter', 'todesurs', 'begrtag', 'begrort', 'quelle', 'sonstiges',
    'kommentar', 'tx');
  OEMFelder: set of TAhnenDOSFeld = [adName, adVornamen, adBeruf,
    adLebensorte, adGebort, adTaufort, adTaufpat, adHort1, adTrauz1,
    adHort2, adTrauz2, adHort3, adTrauz3, adStort, adTodesurs, adBegrort,
    adQuelle, adSonstiges, adKommentar];

procedure LeseAhnenDOSDatensatz(AQuelle: TDataSet;
  out ADatensatz: TAhnenDOSDatensatz);
var
  Feld: TAhnenDOSFeld;
begin
  ADatensatz.Nummer := AQuelle.FieldByName('num').AsInteger;
  for Feld := Low(TAhnenDOSFeld) to High(TAhnenDOSFeld) do
    ADatensatz.Texte[Feld] := AQuelle.FieldByName(Feldnamen[Feld]).AsString;
end;

procedure VerarbeiteAhnenDOSDatensatz(var ADatensatz: TAhnenDOSDatensatz);
var
  Feld: TAhnenDOSFeld;
  Text: AnsiString;
begin
  for Feld := Low(TAhnenDOSFeld) to High(TAhnenDOSFeld) do
    if Feld in OEMFelder then
    begin
      Text := ADatensatz.Texte[Feld];
      if Trim(Text) = '' then
        ADatensatz.Texte[Feld] := ''
      else
      begin
        UniqueString(Text);
        if OemToCharA(PAnsiChar(Text), PAnsiChar(Text)) then
          ADatensatz.Texte[Feld] := Text
        else
          ADatensatz.Texte[Feld] := '';
      end;
    end;
end;

procedure SchreibeAhnenDOSDatensatz(AZiel: TDataSet;
  const ADatensatz: TAhnenDOSDatensatz);
var
  Feld: TAhnenDOSFeld;
begin
  AZiel.Append;
  AZiel.FieldByName('num').AsInteger := ADatensatz.Nummer;
  for Feld := Low(TAhnenDOSFeld) to High(TAhnenDOSFeld) do
    AZiel.FieldByName(Feldnamen[Feld]).AsString := ADatensatz.Texte[Feld];
  AZiel.Post;
end;

procedure KopiereAhnenDOSDatensatz(AQuelle, AZiel: TDataSet);
var
  Datensatz: TAhnenDOSDatensatz;
begin
  LeseAhnenDOSDatensatz(AQuelle, Datensatz);
  VerarbeiteAhnenDOSDatensatz(Datensatz);
  SchreibeAhnenDOSDatensatz(AZiel, Datensatz);
end;

procedure VerarbeiteAhnenDOSPerson(const AQuelle: TAhnenDOSDatensatz;
  var APerson: TAhnenDOSPerson; AOffset: Integer);
var
  Kommentar: TStringList;
  i: Integer;
  Text: AnsiString;
begin
  APerson.Nummer := AQuelle.Nummer + AOffset;
  APerson.Offset := AOffset;
  APerson.VaterCode := Copy(AQuelle.Texte[adCode], 5, 4);
  APerson.HatVater := (APerson.VaterCode > '00000') and
    (APerson.VaterCode <> '');
  APerson.MutterCode := Copy(AQuelle.Texte[adCode], 9, 4);
  APerson.HatMutter := (APerson.MutterCode > '00000') and
    (APerson.MutterCode <> '');
  APerson.Name := AQuelle.Texte[adName];
  APerson.Vornamen := AQuelle.Texte[adVornamen];
  APerson.Beruf := AQuelle.Texte[adBeruf];
  APerson.Geschlecht := LowerCase(AQuelle.Texte[adGeschlecht]);
  if UCaseOSB(APerson.Geschlecht) = 'F' then
    APerson.Geschlecht := 'w';
  APerson.Religion := AQuelle.Texte[adReligion];
  APerson.Gebtag := AQuelle.Texte[adGebtag];
  APerson.Gebmonat := AQuelle.Texte[adGebmonat];
  APerson.Gebjahr := AQuelle.Texte[adGebjahr];
  APerson.Gebort := AQuelle.Texte[adGebort];
  APerson.Tauftag := Copy(AQuelle.Texte[adTauftag], 1, 2);
  APerson.Taufmonat := Copy(AQuelle.Texte[adTauftag], 4, 2);
  APerson.Taufjahr := Copy(AQuelle.Texte[adTauftag], 7, 4);
  APerson.Taufort := AQuelle.Texte[adTaufort];
  APerson.Taufpat := AQuelle.Texte[adTaufpat];
  APerson.Sttag := AQuelle.Texte[adSttag];
  APerson.Stmonat := AQuelle.Texte[adStmonat];
  APerson.Stjahr := AQuelle.Texte[adStjahr];
  APerson.Stort := AQuelle.Texte[adStort];
  APerson.Todesurs := AQuelle.Texte[adTodesurs];
  APerson.Begtag := Copy(AQuelle.Texte[adBegrtag], 1, 2);
  APerson.Begmonat := Copy(AQuelle.Texte[adBegrtag], 4, 2);
  APerson.Begjahr := Copy(AQuelle.Texte[adBegrtag], 7, 4);
  APerson.Begort := AQuelle.Texte[adBegrort];
  APerson.Lebensort := AQuelle.Texte[adLebensorte];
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
  APerson.Quelle := AQuelle.Texte[adQuelle];
  APerson.Sonstiges := AQuelle.Texte[adSonstiges];

  Kommentar := TStringList.Create;
  try
    Kommentar.Text := AQuelle.Texte[adKommentar];
    for i := 0 to Kommentar.Count - 1 do
      if Copy(Kommentar[i], Length(Kommentar[i]), 1) = #$EC then
      begin
        Text := Kommentar[i];
        Kommentar[i] := Copy(Text, 1, Length(Text) - 1);
      end;
    APerson.KommentarZeilen := Kommentar.Text;
  finally
    Kommentar.Free;
  end;
end;

procedure SchreibeAhnenDOSPerson(AZiel: TDataSet;
  const APerson: TAhnenDOSPerson; AKommentar: TStrings;
  AOnKommentar: TOnAhnenDOSPersonKommentar);
var
  s: AnsiString;
begin
  AZiel.Append;
  AZiel.FieldByName('Nummer').AsInteger := APerson.Nummer;
  if APerson.HatVater then
    AZiel.FieldByName('Vater').AsInteger :=
      StrToInt(Trim(APerson.VaterCode)) + APerson.Offset;
  if APerson.HatMutter then
    AZiel.FieldByName('Mutter').AsInteger :=
      StrToInt(Trim(APerson.MutterCode)) + APerson.Offset;
  AZiel.FieldByName('Name').AsString := APerson.Name;
  AZiel.FieldByName('Vornamen').AsString := APerson.Vornamen;
  AZiel.FieldByName('Beruf').AsString := APerson.Beruf;
  AZiel.FieldByName('Geschlecht').AsString := APerson.Geschlecht;
  AZiel.FieldByName('Religion').AsString := APerson.Religion;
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
  begin
    AZiel.FieldByName('Kommentar').AsString :=
      AZiel.FieldByName('Kommentar').AsString + #13#10#13#10;
    if Assigned(AOnKommentar) then
      AOnKommentar(AZiel.FieldByName('Kommentar').AsString);
  end;
  s := '';
  if APerson.Sonstiges <> '' then
    s := s + 'Bemerk.: ' + APerson.Sonstiges + #13#10;
  if APerson.Quelle <> '' then
    s := s + 'Qu.: ' + APerson.Quelle + #13#10;
  AZiel.FieldByName('Kommentar').AsString :=
    AZiel.FieldByName('Kommentar').AsString + s;

  AZiel.FieldByName('Lebensort').AsString := APerson.Lebensort;
  AZiel.FieldByName('Lebt').AsString := APerson.Lebt;
  AZiel.FieldByName('Indj').AsString := APerson.Indj;
  AZiel.FieldByName('Indm').AsString := APerson.Indm;
  AZiel.FieldByName('Indt').AsString := APerson.Indt;
  try
    AZiel.Post;
  except
  end;
end;

procedure KopiereAhnenDOSPerson(AQuelle, AZiel: TDataSet;
  AKommentar: TStrings; AOffset: Integer;
  AOnKommentar: TOnAhnenDOSPersonKommentar);
var
  Quelle: TAhnenDOSDatensatz;
  Person: TAhnenDOSPerson;
begin
  LeseAhnenDOSDatensatz(AQuelle, Quelle);
  VerarbeiteAhnenDOSPerson(Quelle, Person, AOffset);
  SchreibeAhnenDOSPerson(AZiel, Person, AKommentar, AOnKommentar);
end;

function LeseAhnenDOSEhe(AQuelle: TDataSet; AIndex: Integer;
  out AEhe: TAhnenDOSEhe): Boolean;
var
  Suffix: string;
begin
  AEhe.PartnerCode := Copy(AQuelle.FieldByName('code').AsString,
    (AIndex - 1) * 5 + 13, 4);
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

procedure VerarbeiteAhnenDOSEhe(var AEhe: TAhnenDOSEhe; AOffset: Integer);
begin
  AEhe.Nummer := AEhe.Nummer + AOffset;
  AEhe.PartnerNummer := StrToInt(Trim(AEhe.PartnerCode)) + AOffset;
end;

procedure SchreibeAhnenDOSEhe(AZiel: TDataSet; const AEhe: TAhnenDOSEhe);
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
  try
    AZiel.Post;
  except
  end;
end;

procedure KopiereAhnenDOSEhe(AQuelle, AZiel: TDataSet; AIndex, AOffset: Integer);
var
  Ehe: TAhnenDOSEhe;
begin
  if LeseAhnenDOSEhe(AQuelle, AIndex, Ehe) then
  begin
    VerarbeiteAhnenDOSEhe(Ehe, AOffset);
    SchreibeAhnenDOSEhe(AZiel, Ehe);
  end;
end;

end.
