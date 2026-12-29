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
  P: PByte;
  Kurz: ShortString;
  Datum, Formatiert, Partner: AnsiString;

  function Datensatz(AZeile: Integer): PByte;
  begin
    if (AZeile < 1) or (AZeile > Length(ASpiegel)) then
      raise Exception.Create('Zu viele Personen fuer den Vorfahrenspiegel.');
    Result := @ASpiegel[AZeile - 1][0];
  end;

  procedure SchreibeKurz(APosition: PByte; const AWert: AnsiString);
  begin
    Kurz := Copy(AWert, 1, 40);
    PShortString(APosition)^ := Kurz;
  end;

begin
  if (AGenerationen < 0) or (AGenerationen > 30) then
    raise Exception.Create('Ungueltige Generationenzahl fuer den Vorfahrenspiegel.');

  for I := 1 to Length(ASpiegel) do
  begin
    P := Datensatz(I);
    PInteger(P)^ := 0;
    if I > 1 then
    begin
      PInteger(PAnsiChar(P) - $10)^ := 0;
      PInteger(PAnsiChar(P) - 8)^ := 0;
    end;
    (PAnsiChar(P) + $137)^ := #0;
    PInteger(PAnsiChar(P) + $C)^ := 0;
    PInteger(PAnsiChar(P) + 8)^ := 0;
    PInteger(PAnsiChar(P) + $10)^ := 0;
    PInteger(PAnsiChar(P) + $14)^ := 0;
    PInteger(PAnsiChar(P) + 4)^ := 0;
    (PAnsiChar(P) + $189)^ := #0;
  end;

  AQuelle.Oeffne(AStart);
  try
    PInteger(PAnsiChar(Datensatz(1)) + 8)^ := 1;
    Person := AQuelle.LesePerson(AStart);
    PInteger(Datensatz(1))^ := Person.Nummer;
    MaxStufe := -1;
    ElternAnzahl := 1;
    Abbruch := 0;
    Rest := Round(Power(2.0, AGenerationen)) - 1;
    Zeile := 1;
    while Rest > 0 do
    begin
      P := Datensatz(Zeile);
      Nummer := PInteger(P)^;
      if Nummer > 0 then
      begin
        Person := AQuelle.LesePerson(Nummer);
        Nummer := Person.Nummer;
        PInteger(P)^ := Nummer;
        SchreibeKurz(PByte(PAnsiChar(P) + $137), Trim(UpperCase(Person.Geschlecht)));
        SchreibeKurz(PByte(PAnsiChar(P) + $10E), Person.ID);
        SchreibeKurz(PByte(PAnsiChar(P) + $160), Person.Religion);
        PInteger(PAnsiChar(P) + 8)^ := Zeile;
        if (Person.Vater > 0) or (Person.Mutter > 0) then
          PInteger(PAnsiChar(P) + 4)^ := 1;
      end
      else
      begin
        PInteger(P)^ := 0;
        PInteger(PAnsiChar(P) + 8)^ := Zeile;
      end;

      if PShortString(PAnsiChar(P) + $137)^ = 'W' then
      begin
        Vorher := 0;
        if Zeile > 1 then Vorher := PInteger(PAnsiChar(P) - $214)^;
        if AQuelle.LeseVerbindung(Nummer, Vorher, Verbindung) then
        begin
          Partner := '';
          if Pos('Ehes', Verbindung.Art) > 0 then
          begin
            if (Trim(Verbindung.SaJahr) <> '') or (Trim(Verbindung.SaOrt) <> '') then
            begin
              Datum := Verbindung.SaTag + '.' + Verbindung.SaMonat + '.' + Verbindung.SaJahr;
              FormatiereGrafikDatum(Datum, Formatiert);
              Partner := 'ooS ' + Formatiert + ' ' + Verbindung.SaOrt;
            end
            else
            begin
              Datum := Verbindung.HTag + '.' + Verbindung.HMonat + '.' + Verbindung.HJahr;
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
            SchreibeKurz(PByte(PAnsiChar(P) - $8B), Partner);
        end;
      end;

      for J := 0 to $28 do
        if (Zeile >= Round(Power(2.0, J))) and (J > MaxStufe) then
        begin
          PInteger(PAnsiChar(P) + $C)^ := J + 1;
          MaxStufe := J;
          if ElternAnzahl = 0 then Abbruch := 1 else ElternAnzahl := 0;
        end;
      if Abbruch = 1 then Break;
      Basis := Round(Power(2.0, MaxStufe));
      PInteger(PAnsiChar(P) + $10)^ := Basis * AVerschiebung + Zeile - Basis;
      PInteger(PAnsiChar(P) + $14)^ := Zeile;
      if Nummer > 0 then
      begin
        if Person.Vater > 0 then
        begin
          PInteger(Datensatz(2 * Zeile))^ := Person.Vater;
          Inc(ElternAnzahl);
        end;
        if Person.Mutter > 0 then
        begin
          PInteger(Datensatz(2 * Zeile + 1))^ := Person.Mutter;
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
