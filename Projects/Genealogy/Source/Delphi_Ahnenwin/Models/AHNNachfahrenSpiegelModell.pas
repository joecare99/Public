unit AHNNachfahrenSpiegelModell;

interface

uses AHNNachfahrenSpiegelQuelle;

procedure ErmittleNachfahrenspiegel(AQuelle: TNachfahrenSpiegelQuelle;
  var AKnoten: TNachfNodes; var AGenerationstexte: array of AnsiString;
  AStart, AGenerationen: Integer; out AErmittelteGenerationen, APersonen: Integer);

implementation

uses SysUtils, AHNGrafikPersonenQuelle, AHNNachfahrenGrafikQuelle,
  AHNVerwandtschaftsFormat;

procedure ErmittleNachfahrenspiegel(AQuelle: TNachfahrenSpiegelQuelle;
  var AKnoten: TNachfNodes; var AGenerationstexte: array of AnsiString;
  AStart, AGenerationen: Integer; out AErmittelteGenerationen, APersonen: Integer);
var
  KnotenIndex, Zeile, Spalte, Reihenfolge, Generation, I, Anzahl, LetzteMutter: Integer;
  Nummer, VaterRef, MutterRef, P1, P2, J: Integer;
  Person, PartnerPerson: TGrafikPersonStammdaten;
  Verbindungen: TNachfSpiegelVerbindungen;
  Knoten: PNachfNode;
  Text: AnsiString;

  function NeuerKnoten: PNachfNode;
  begin
    if KnotenIndex >= High(AKnoten) then
      raise Exception.Create('Zu viele Personen fuer den Nachfahrenspiegel.');
    Result := @AKnoten[KnotenIndex];
    Result^.Row := Zeile;
    Result^.Col := Spalte;
    Result^.Order := Reihenfolge;
  end;

  procedure Weiter;
  begin
    Inc(KnotenIndex);
    Inc(Spalte);
    Inc(Reihenfolge);
  end;

  function NummerText(AWert: Integer): AnsiString;
  begin
    FormatiereGrafikNummer(AWert, Result);
  end;

  procedure ErgaenzeKinder(const APerson: TGrafikPersonStammdaten;
    APartner, ARef1, ARef2: Integer);
  var
    Kinder: TGrafikKinder;
    K, Vater, Mutter: Integer;
  begin
    Kinder := AQuelle.LeseKinder(APerson.Nummer, APerson.Geschlecht);
    for K := 0 to High(Kinder) do
      if Kinder[K].AndererElternteil = APartner then
      begin
        if UpperCase(APerson.Geschlecht) = 'M' then
        begin
          Vater := ARef1;
          Mutter := ARef2;
        end
        else
        begin
          Vater := ARef2;
          Mutter := ARef1;
        end;
        AGenerationstexte[Generation + 1] :=
          AGenerationstexte[Generation + 1] + NummerText(Kinder[K].Nummer) +
          NummerText(Vater) + NummerText(Mutter);
      end;
  end;

  function Verbindungstext(const V: TGrafikVerbindungStammdaten;
    AStartperson: Boolean): AnsiString;
  var
    Datum: AnsiString;
  begin
    Result := '';
    if (Trim(V.SaJahr) <> '') or (Trim(V.SaOrt) <> '') then
    begin
      if AStartperson then Result := 'ooS ' + V.SaTag + '.' + V.SaJahr + ' ' + V.SaOrt
      else
      begin
        Datum := 'ooS ' + V.SaTag + '.' + V.SaMonat + '.' + V.SaJahr;
        FormatiereGrafikDatum(Datum, Result);
        Result := Result + ' ' + V.SaOrt;
      end;
    end
    else if (Trim(V.HJahr) <> '') or (Trim(V.HOrt) <> '') then
    begin
      if Pos('Ehesch', V.Art) > 0 then
      begin
        if AStartperson then Result := 'ooK ' + V.HTag + '.' + V.HJahr + ' ' + V.HOrt
        else
        begin
          Datum := 'ooK ' + V.HTag + '.' + V.HMonat + '.' + V.HJahr;
          FormatiereGrafikDatum(Datum, Result);
          Result := Result + ' ' + V.HOrt;
        end;
      end
      else if Pos('and', V.Art) > 0 then Result := 'o-o ' + V.HJahr;
    end
    else if Pos('Ehesch', V.Art) > 0 then Result := 'oo';
  end;

  procedure VerarbeiteVerbindungen(const APerson: TGrafikPersonStammdaten;
    AStartperson: Boolean);
  var
    V: Integer;
    Geschlecht: AnsiString;
  begin
    P2 := 0;
    Verbindungen := AQuelle.LeseVerbindungen(APerson.Nummer);
    for V := 0 to High(Verbindungen) do
    begin
      Knoten := NeuerKnoten;
      Knoten^.Nummer := Verbindungen[V].Partner;
      Knoten^.Flag2 := 1;
      P2 := Reihenfolge;
      if AStartperson then
      begin
        Geschlecht := UpperCase(APerson.Geschlecht);
        if Geschlecht = 'M' then Geschlecht := 'W'
        else if Geschlecht = 'W' then Geschlecht := 'M' else Geschlecht := '';
      end
      else
      begin
        PartnerPerson := AQuelle.LesePerson(Verbindungen[V].Partner);
        Geschlecht := UpperCase(PartnerPerson.Geschlecht);
      end;
      PShortString(@Knoten^.Raw[0])^ := Copy(Geschlecht, 1, 50);
      PShortString(@Knoten^.Raw[51])^ :=
        Copy(Verbindungstext(Verbindungen[V].Ereignis, AStartperson), 1, 50);
      Weiter;
      AGenerationstexte[Generation] := AGenerationstexte[Generation] +
        NummerText(Verbindungen[V].Partner) + '            ';
      ErgaenzeKinder(APerson, Verbindungen[V].Partner, P1, P2);
    end;
    ErgaenzeKinder(APerson, 0, P1, P2);
  end;

begin
  if (Length(AGenerationstexte) < 51) or
    (AGenerationen < 0) or (AGenerationen > 49) then
    raise Exception.Create('Ungueltige Generationenzahl fuer den Nachfahrenspiegel.');
  for I := 1 to High(AKnoten) do FillChar(AKnoten[I], SizeOf(TNachfNode), 0);
  for I := 1 to 50 do AGenerationstexte[I] := '';
  AQuelle.Oeffne(AStart);
  try
    KnotenIndex := 1;
    Zeile := 1;
    Spalte := 1;
    Reihenfolge := 1;
    Generation := 1;
    Person := AQuelle.LesePerson(AStart);
    Knoten := NeuerKnoten;
    Knoten^.Nummer := AStart;
    Knoten^.Ref1 := Person.Vater;
    Knoten^.Ref2 := Person.Mutter;
    PShortString(@Knoten^.Raw[0])^ := Copy(UpperCase(Person.Geschlecht), 1, 50);
    P1 := Reihenfolge;
    Weiter;
    AGenerationstexte[1] := NummerText(AStart) + NummerText(0) + NummerText(0);
    VerarbeiteVerbindungen(Person, True);
    Inc(Generation);
    while Generation <= AGenerationen do
    begin
      Inc(Zeile);
      Spalte := 1;
      if Trim(AGenerationstexte[Generation]) = '' then Break;
      LetzteMutter := 0;
      Anzahl := Round(Length(AGenerationstexte[Generation]) / 18);
      for I := 1 to Anzahl do
      begin
        Text := AGenerationstexte[Generation];
        Nummer := StrToInt(Copy(Text, (I - 1) * 18 + 1, 6));
        VaterRef := StrToInt(Copy(Text, (I - 1) * 18 + 7, 6));
        MutterRef := StrToInt(Copy(Text, (I - 1) * 18 + 13, 6));
        Person := AQuelle.LesePerson(Nummer);
        Knoten := NeuerKnoten;
        Knoten^.Nummer := Person.Nummer;
        Knoten^.Ref1 := VaterRef;
        Knoten^.Ref2 := MutterRef;
        Knoten^.Flag1 := 1;
        PShortString(@Knoten^.Raw[0])^ := Copy(UpperCase(Person.Geschlecht), 1, 50);
        P1 := Reihenfolge;
        if MutterRef <> LetzteMutter then
        begin
          Knoten^.Flag3 := 1;
          LetzteMutter := MutterRef;
        end;
        Weiter;
        VerarbeiteVerbindungen(Person, False);
      end;
      Inc(Generation);
    end;
    AErmittelteGenerationen := Generation - 1;
    APersonen := 0;
    for J := 1 to KnotenIndex - 1 do
      if AKnoten[J].Nummer > 0 then Inc(APersonen);
  finally
    AQuelle.Schliesse(AStart);
  end;
end;

end.
