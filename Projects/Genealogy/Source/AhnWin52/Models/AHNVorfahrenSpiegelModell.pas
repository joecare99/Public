unit AHNVorfahrenSpiegelModell;

interface

uses AHNVorfahrenSpiegelQuelle;

function ErmittleVorfahrenspiegel(AQuelle: TVorfahrenSpiegelQuelle;
  var ASpiegel: TPersonRecs; AStart, AGenerationen, AVerschiebung: Integer): Boolean;

implementation

uses SysUtils, Math, AHNVerwandtschaftsFormat;

function ErmittleVorfahrenspiegel(AQuelle: TVorfahrenSpiegelQuelle;
  var ASpiegel: TPersonRecs; AStart, AGenerationen, AVerschiebung: Integer): Boolean;
var
  I, Zeile, Anzahl, MaxStufe, ElternAnzahl, Abbruch, Rest, J, Basis: Integer;
  Nummer, Vorher: Integer;
  Person: TSpiegelPerson;
  Verbindung: TSpiegelVerbindung;
  P: PPersonRec;
  Datum, Formatiert, Partner: AnsiString;

  function Datensatz(AZeile: Integer): PPersonRec;
  begin
    if (AZeile < 1) or (AZeile > Length(ASpiegel)) then
      raise Exception.Create('Zu viele Personen fuer den Vorfahrenspiegel.');
    Result := @ASpiegel[AZeile - 1];
  end;

begin
  if (AGenerationen < 0) or (AGenerationen > 30) then
    raise Exception.Create('Ungueltige Generationenzahl fuer den Vorfahrenspiegel.');

  for I := 1 to Length(ASpiegel) do
  begin
    ASpiegel[I - 1] := Default(TPersonRec);
  end;

  AQuelle.Oeffne(AStart);
  try
    Datensatz(1)^.Position := 1;
    Person := AQuelle.LesePerson(AStart);
    Datensatz(1)^.Nummer := Person.Nummer;
    MaxStufe := -1;
    ElternAnzahl := 1;
    Abbruch := 0;
    Rest := Round(Power(2.0, AGenerationen)) - 1;
    Zeile := 1;
    while Rest > 0 do
    begin
      P := Datensatz(Zeile);
      Nummer := P^.Nummer;
      if Nummer > 0 then
      begin
        Person := AQuelle.LesePerson(Nummer);
        Nummer := Person.Nummer;
        P^.Nummer := Nummer;
        P^.Geschlecht := Trim(UpperCase(Person.Geschlecht));
        P^.ID := Person.ID;
        P^.Religion := Person.Religion;
        P^.Position := Zeile;
        if (Person.Vater > 0) or (Person.Mutter > 0) then
          P^.HatEltern := 1;
      end
      else
      begin
        P^.Nummer := 0;
        P^.Position := Zeile;
      end;

      if P^.Geschlecht = 'W' then
      begin
        Vorher := 0;
        if Zeile > 1 then Vorher := Datensatz(Zeile - 1)^.Nummer;
        if AQuelle.LeseVerbindung(Nummer, Vorher, Verbindung) then
        begin
          Partner := '';
          if Pos('Ehes', Verbindung.Art) > 0 then
          begin
            if (Trim(Verbindung.SaJahr) <> '') or (Trim(Verbindung.SaOrt) <> '') then
            begin
              Datum := Verbindung.SaTag + '.' + Verbindung.SaMonat + '.' + Verbindung.SaJahr;
              Formatiert := '';
              FormatiereGrafikDatum(Datum, Formatiert);
              Partner := 'ooS ' + Formatiert + ' ' + Verbindung.SaOrt;
            end
            else
            begin
              Datum := Verbindung.HTag + '.' + Verbindung.HMonat + '.' + Verbindung.HJahr;
              Formatiert := '';
              FormatiereGrafikDatum(Datum, Formatiert);
              Partner := 'oo ' + Formatiert + ' ' + Verbindung.HOrt;
            end;
          end
          else if Pos('and', Verbindung.Art) > 0 then
          begin
            Datum := Verbindung.HTag + '.' + Verbindung.HMonat + '.' + Verbindung.HJahr;
            FormatiereGrafikDatum(Datum, Formatiert);
            Partner := 'o-o ' + Formatiert + ' ' + Verbindung.HOrt;
          end;
          if (Trim(Partner) <> '') and (Zeile > 1) then
            Datensatz(Zeile - 1)^.Verbindungstext := Partner;
        end;
      end;

      for J := 0 to $28 do
        if (Zeile >= Round(Power(2.0, J))) and (J > MaxStufe) then
        begin
          P^.Generation := J + 1;
          MaxStufe := J;
          if ElternAnzahl = 0 then Abbruch := 1 else ElternAnzahl := 0;
        end;
      if Abbruch = 1 then Break;
      Basis := Round(Power(2.0, MaxStufe));
      P^.Spalte := Basis * AVerschiebung + Zeile - Basis;
      P^.Zeile := Zeile;
      if Nummer > 0 then
      begin
        if Person.Vater > 0 then
        begin
          Datensatz(2 * Zeile)^.Nummer := Person.Vater;
          Inc(ElternAnzahl);
        end;
        if Person.Mutter > 0 then
        begin
          Datensatz(2 * Zeile + 1)^.Nummer := Person.Mutter;
          Inc(ElternAnzahl);
        end;
      end;
      Inc(Zeile);
      Dec(Rest);
    end;
    Anzahl := AGenerationen;
    if MaxStufe + 1 < Anzahl then Anzahl := MaxStufe;
    Result := Anzahl > 3;
  finally
    AQuelle.Positioniere(AStart);
  end;
end;

end.
