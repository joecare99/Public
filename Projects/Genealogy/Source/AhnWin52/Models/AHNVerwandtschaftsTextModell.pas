unit AHNVerwandtschaftsTextModell;

interface

uses Classes;

type
  TGrafikEreignis = record
    Tag, Monat, Jahr, Ort: AnsiString;
  end;
  TGrafikPerson = record
    Name, Vornamen, Religion, Beruf, Hausname: AnsiString;
    Geburt, Taufe, Tod, Begraebnis: TGrafikEreignis;
  end;
  TGrafikVerbindung = record
    Art: AnsiString;
    Standesamt, Kirche: TGrafikEreignis;
  end;
  TGrafikVerbindungen = array of TGrafikVerbindung;
  TGrafikTextOptionen = record
    Religion, Beruf, Hausname: Boolean;
    Vorfahren, Nachfahren: Boolean;
    MitVerbindungen: Boolean;
  end;

procedure ErzeugeGrafiktexte(const APerson: TGrafikPerson;
  const AVerbindungen: TGrafikVerbindungen;
  const AOptionen: TGrafikTextOptionen; AZeilen: TStrings);

implementation

uses SysUtils, AHNVerwandtschaftsFormat, AHNVorfahrenUIStrings;

procedure ErzeugeGrafiktexte(const APerson: TGrafikPerson;
  const AVerbindungen: TGrafikVerbindungen;
  const AOptionen: TGrafikTextOptionen; AZeilen: TStrings);
var
  Text, Zusatz: AnsiString;

  function HatDaten(const AEreignis: TGrafikEreignis): Boolean;
  begin
    Result := ((Trim(AEreignis.Tag) <> '') and
      (Trim(AEreignis.Tag) <> '..')) or
      ((Trim(AEreignis.Monat) <> '') and
       (Trim(AEreignis.Monat) <> '..')) or
      ((Trim(AEreignis.Jahr) <> '') and
       (Trim(AEreignis.Jahr) <> '..')) or (Trim(AEreignis.Ort) <> '');
  end;

  procedure EreignisHinzufuegen(const APrefix: AnsiString;
    const AEreignis: TGrafikEreignis);
  var
    Datum, Text: AnsiString;
  begin
    Datum := FormatiereGrafikEreignisdatum(AEreignis.Tag,
      AEreignis.Monat, AEreignis.Jahr);
    if (Datum = '') and (Trim(AEreignis.Ort) = '') then
    begin
      FormatiereGrafikDatum(APrefix + ' ' + AEreignis.Tag + '.' +
        AEreignis.Monat + '.' + AEreignis.Jahr, Text);
      AZeilen.Add(Text + ' ');
      Exit;
    end;
    Text := Trim(APrefix);
    if Datum <> '' then
    begin
      if Text <> '' then Text := Text + ' ';
      Text := Text + Datum;
    end;
    if Trim(AEreignis.Ort) <> '' then
    begin
      if Text <> '' then Text := Text + ' ';
      Text := Text + Trim(AEreignis.Ort);
    end;
    AZeilen.Add(Text);
  end;

  procedure VerbindungenHinzufuegen(ANachfahren: Boolean);
  var
    Verbindung, Prefix: AnsiString;
    I: Integer;
  begin
    if not AOptionen.MitVerbindungen or (Length(AVerbindungen) = 0) then
      Exit;
    AZeilen.Add('--------');
    for I := 0 to High(AVerbindungen) do
    begin
      Verbindung := 'o-o';
      if Pos('Ehe', AVerbindungen[I].Art) > 0 then Verbindung := 'oo';
      if Verbindung = 'oo' then
      begin
        if HatDaten(AVerbindungen[I].Standesamt) then
        begin
          Prefix := Verbindung;
          if ANachfahren then
            Prefix := Verbindung + ' ' + Trim(VorfahrenStandesamtPraefix);
          EreignisHinzufuegen(Prefix, AVerbindungen[I].Standesamt);
        end
        else if HatDaten(AVerbindungen[I].Kirche) then
        begin
          Prefix := Verbindung;
          if ANachfahren and (AVerbindungen[I].Kirche.Tag <> 'HK') then
            Prefix := Verbindung + ' (K)';
          EreignisHinzufuegen(Prefix, AVerbindungen[I].Kirche);
        end
        else
          AZeilen.Add(Verbindung);
      end
      else
        EreignisHinzufuegen(Verbindung, AVerbindungen[I].Kirche);
    end;
  end;

begin
  AZeilen.Clear;
  if AOptionen.Religion then
    Text := GrafikNameMitBekenntnis(APerson.Name, APerson.Religion,
      APerson.Vornamen)
  else
    Text := APerson.Name + ' ' + APerson.Vornamen;
  AZeilen.Add(Text);
  Zusatz := '';
  if AOptionen.Beruf and (Trim(APerson.Beruf) <> '') then
    Zusatz := APerson.Beruf;
  if AOptionen.Hausname and (Trim(APerson.Hausname) <> '') then
  begin
    if Zusatz <> '' then Zusatz := Zusatz + ' ';
    Zusatz := Zusatz + APerson.Hausname;
  end;
  if Length(Zusatz) > 0 then AZeilen.Add(Zusatz);
  if HatDaten(APerson.Geburt) then
    EreignisHinzufuegen('*', APerson.Geburt)
  else if HatDaten(APerson.Taufe) then
    EreignisHinzufuegen('~', APerson.Taufe);
  if HatDaten(APerson.Tod) then
    EreignisHinzufuegen('+', APerson.Tod)
  else if HatDaten(APerson.Begraebnis) then
    EreignisHinzufuegen('#', APerson.Begraebnis);
  if AOptionen.Vorfahren then VerbindungenHinzufuegen(False);
  if AOptionen.Nachfahren then VerbindungenHinzufuegen(True);
end;

end.
