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

uses SysUtils, AHNVerwandtschaftsFormat;

procedure ErzeugeGrafiktexte(const APerson: TGrafikPerson;
  const AVerbindungen: TGrafikVerbindungen;
  const AOptionen: TGrafikTextOptionen; AZeilen: TStrings);
var
  Text, Zusatz: AnsiString;

  function HatDaten(const AEreignis: TGrafikEreignis): Boolean;
  begin
    Result := (Trim(AEreignis.Jahr) <> '') or (Trim(AEreignis.Ort) <> '');
  end;

  procedure EreignisHinzufuegen(const APrefix: AnsiString;
    const AEreignis: TGrafikEreignis);
  var
    Datum, Formatiert: AnsiString;
  begin
    Datum := APrefix + AEreignis.Tag + '.' + AEreignis.Monat + '.' +
      AEreignis.Jahr;
    FormatiereGrafikDatum(Datum, Formatiert);
    AZeilen.Add(Formatiert + ' ' + AEreignis.Ort);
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
          Prefix := Verbindung + ' ';
          if ANachfahren then Prefix := Verbindung + ' (S) ';
          EreignisHinzufuegen(Prefix, AVerbindungen[I].Standesamt);
        end
        else if HatDaten(AVerbindungen[I].Kirche) then
        begin
          Prefix := Verbindung + ' ';
          if ANachfahren and (AVerbindungen[I].Kirche.Tag <> 'HK') then
            Prefix := Verbindung + ' (K) ';
          EreignisHinzufuegen(Prefix, AVerbindungen[I].Kirche);
        end
        else
          AZeilen.Add(Verbindung);
      end
      else
        EreignisHinzufuegen(Verbindung + ' ', AVerbindungen[I].Kirche);
    end;
  end;

begin
  AZeilen.Clear;
  Text := APerson.Name;
  if AOptionen.Religion and (Trim(APerson.Religion) <> '') then
    Text := Text + ' ' + #1 + '(' + Trim(APerson.Religion) + ')' + #2;
  if AOptionen.Religion then
  begin
    if Trim(APerson.Vornamen) <> '' then Text := Text + ' ' + APerson.Vornamen;
  end
  else
    Text := Text + ' ' + APerson.Vornamen;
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
    EreignisHinzufuegen('* ', APerson.Geburt)
  else if HatDaten(APerson.Taufe) then
    EreignisHinzufuegen('~ ', APerson.Taufe);
  if HatDaten(APerson.Tod) then
    EreignisHinzufuegen('+ ', APerson.Tod)
  else if HatDaten(APerson.Begraebnis) then
    EreignisHinzufuegen('# ', APerson.Begraebnis);
  if AOptionen.Vorfahren then VerbindungenHinzufuegen(False);
  if AOptionen.Nachfahren then VerbindungenHinzufuegen(True);
end;

end.
