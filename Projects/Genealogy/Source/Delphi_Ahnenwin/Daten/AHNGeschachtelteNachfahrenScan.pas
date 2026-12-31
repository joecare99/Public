unit AHNGeschachtelteNachfahrenScan;

interface

uses Classes, DB, AHNDatenmodul, AHNGeschachtelteNachfahrenDaten;

procedure ErzeugeGeschachtelteNachfahren(ADaten: TDataModule2;
  APersonen, APersonen6, APersonen7, AEhen4: TDataSet;
  AStartNummer: Integer; const AGeschlecht: string; AZeilen: TStrings;
  AStartpersonFormatieren: TGeschachtelteStartpersonFormatieren;
  APersonFormatieren: TGeschachteltePersonFormatieren;
  const AFormatRegeln: TGeschachtelteFormatRegeln;
  out ATitel, AUntertitel: string);

implementation

uses SysUtils, AHNDatenSchema, AHNDatenmodulUIStrings;

procedure ErzeugeGeschachtelteNachfahren(ADaten: TDataModule2;
  APersonen, APersonen6, APersonen7, AEhen4: TDataSet;
  AStartNummer: Integer;
  const AGeschlecht: string; AZeilen: TStrings;
  AStartpersonFormatieren: TGeschachtelteStartpersonFormatieren;
  APersonFormatieren: TGeschachteltePersonFormatieren;
  const AFormatRegeln: TGeschachtelteFormatRegeln;
  out ATitel, AUntertitel: string);
var
  vaterIstElternteil: Boolean;
  zeilenText: string;
  startperson: TGeschachtelteStartperson;

  function Partnerliste(ANummer: Integer): string;
  var
    Partner: TGeschachteltePartnerDaten;
  begin
    Result := '';
    ADaten.Sortiere(AEhen4, soNummer);
    if not ADaten.Suche(AEhen4, [ANummer]) then Exit;
    while not AEhen4.Eof do
    begin
      if AEhen4.FieldByName('Nummer').AsInteger <> ANummer then
        Break;
      if AEhen4.FieldByName('Epnum').AsInteger > 0 then
      begin
        Partner.Nummer := AEhen4.FieldByName('Epnum').AsInteger;
        Partner.Satag := AEhen4.FieldByName('Satag').AsString;
        Partner.Samonat := AEhen4.FieldByName('Samonat').AsString;
        Partner.Sajahr := AEhen4.FieldByName('Sajahr').AsString;
        Partner.Saort := AEhen4.FieldByName('Saort').AsString;
        Partner.Htag := AEhen4.FieldByName('Htag').AsString;
        Partner.Hmonat := AEhen4.FieldByName('Hmonat').AsString;
        Partner.Hjahr := AEhen4.FieldByName('Hjahr').AsString;
        Partner.Verbindung := AEhen4.FieldByName('Verbind').AsString;
        Result := AFormatRegeln.Ergaenzen(Result, Partner);
      end;
      AEhen4.Next;
    end;
  end;

  function LeseAktuellePerson: TGeschachteltePerson;
  begin
    Result.Name := APersonen7.FieldByName('Name').AsString;
    Result.Vornamen := APersonen7.FieldByName('Vornamen').AsString;
    Result.Gebtag := APersonen7.FieldByName('Gebtag').AsString;
    Result.Gebmonat := APersonen7.FieldByName('Gebmonat').AsString;
    Result.Gebjahr := APersonen7.FieldByName('Gebjahr').AsString;
    Result.Gebort := APersonen7.FieldByName('Gebort').AsString;
    Result.Tauftag := APersonen7.FieldByName('Tauftag').AsString;
    Result.Taufmonat := APersonen7.FieldByName('Taufmonat').AsString;
    Result.Taufjahr := APersonen7.FieldByName('Taufjahr').AsString;
    Result.Taufort := APersonen7.FieldByName('Taufort').AsString;
    Result.Sttag := APersonen7.FieldByName('Sttag').AsString;
    Result.Stmonat := APersonen7.FieldByName('Stmonat').AsString;
    Result.Stjahr := APersonen7.FieldByName('Stjahr').AsString;
    Result.Stort := APersonen7.FieldByName('Stort').AsString;
    Result.Begtag := APersonen7.FieldByName('Begtag').AsString;
    Result.Begmonat := APersonen7.FieldByName('Begmonat').AsString;
    Result.Begjahr := APersonen7.FieldByName('Begjahr').AsString;
    Result.Begort := APersonen7.FieldByName('Begort').AsString;
  end;

  procedure ZeileAktuellePerson(const AEinschub: string);
  begin
    AZeilen.Add(APersonFormatieren(LeseAktuellePerson, AEinschub, '', '', False));
  end;

  procedure ZeilePartner(ANummer: Integer; const AKette: string;
    AIndex: Integer; const AEinschub: string);
  begin
    ADaten.Sortiere(APersonen7, soStandard);
    if ADaten.Suche(APersonen7, [ANummer]) then
      AZeilen.Add(APersonFormatieren(LeseAktuellePerson, AEinschub,
        AFormatRegeln.Marke(AKette, AIndex),
        AFormatRegeln.Datum(AKette, AIndex), True));
  end;

  procedure SetzeTable17KinderIndex(const AGeschlecht: string);
  begin
    vaterIstElternteil := True;
    if UpperCase(AGeschlecht) = 'M' then
    begin
      ADaten.Sortiere(APersonen7, soVater);
    end
    else if UpperCase(AGeschlecht) = 'W' then
    begin
      ADaten.Sortiere(APersonen7, soMutter);
      vaterIstElternteil := False;
    end;
    if (UpperCase(AGeschlecht) <> 'M') and
       (UpperCase(AGeschlecht) <> 'W') then
      ADaten.Sortiere(APersonen7, soStandard);
  end;

  procedure SetzeTable9KinderIndex(const APartnerGeschlecht: string);
  begin
    if UpperCase(APartnerGeschlecht) = 'M' then
    begin
      ADaten.Sortiere(APersonen6, soMutter);
      vaterIstElternteil := False;
    end
    else if UpperCase(APartnerGeschlecht) = 'W' then
    begin
      ADaten.Sortiere(APersonen6, soVater);
      vaterIstElternteil := True;
    end;
  end;

  function Elternteil7: TField;
  begin
    if vaterIstElternteil then Result := APersonen7.FieldByName('Vater')
    else Result := APersonen7.FieldByName('Mutter');
  end;

  function Fehlend7: TField;
  begin
    if vaterIstElternteil then Result := APersonen7.FieldByName('Mutter')
    else Result := APersonen7.FieldByName('Vater');
  end;

  function Elternteil6: TField;
  begin
    if vaterIstElternteil then Result := APersonen6.FieldByName('Vater')
    else Result := APersonen6.FieldByName('Mutter');
  end;

  function Fehlend6: TField;
  begin
    if vaterIstElternteil then Result := APersonen6.FieldByName('Mutter')
    else Result := APersonen6.FieldByName('Vater');
  end;

  procedure FuegeEinelternKinderHinzu(ANummer, AEbene: Integer);
  var
    personGeschlecht: string;
  begin
    if not ADaten.Suche(APersonen7, [ANummer]) then
      Exit;
    personGeschlecht := UpperCase(APersonen7.FieldByName('Geschlecht').AsString);
    SetzeTable17KinderIndex(personGeschlecht);
    if ADaten.Suche(APersonen7, [ANummer]) then
      while Elternteil7.AsInteger = ANummer do
      begin
        if Fehlend7.AsInteger = 0 then
          ZeileAktuellePerson(AFormatRegeln.Einrueckung(AEbene));
        APersonen7.Next;
        if APersonen7.Eof then
          Break;
      end;
    ADaten.Sortiere(APersonen7, soStandard);
  end;

  procedure VerarbeitePaar(ANummer, APartnerNummer, AEbene: Integer);
  var
    kinder: TStringList;
    partnerKetteKind: string;
    i, j, kindNummer, partnerNummer, anzahlPartner: Integer;
    partnerGeschlecht: string;
  begin
    if AEbene >= 3 then
      Exit;
    if not ADaten.Suche(APersonen7, [APartnerNummer]) then
      Exit;
    partnerGeschlecht := UpperCase(APersonen7.FieldByName('Geschlecht').AsString);
    SetzeTable9KinderIndex(partnerGeschlecht);
    kinder := TStringList.Create;
    try
      if ADaten.Suche(APersonen6, [ANummer]) then
        while Elternteil6.AsInteger = ANummer do
        begin
          if Fehlend6.AsInteger = APartnerNummer then
            kinder.Add(IntToStr(APersonen6.FieldByName('Nummer').AsInteger));
          APersonen6.Next;
          if APersonen6.Eof then
            Break;
        end;

      for i := 0 to kinder.Count - 1 do
      begin
        kindNummer := StrToInt(kinder[i]);
        ADaten.Sortiere(APersonen7, soStandard);
        if not ADaten.Suche(APersonen7, [kindNummer]) then
          Continue;
        ZeileAktuellePerson(AFormatRegeln.Einrueckung(AEbene + 1));
        FuegeEinelternKinderHinzu(kindNummer, AEbene + 2);
        if AEbene >= 2 then
          Continue;

        partnerKetteKind := Partnerliste(kindNummer);
        anzahlPartner := AFormatRegeln.Anzahl(partnerKetteKind);
        for j := 1 to anzahlPartner do
        begin
          partnerNummer := AFormatRegeln.Nummer(partnerKetteKind, j);
          ZeilePartner(partnerNummer, partnerKetteKind, j,
            AFormatRegeln.PartnerEinrueckung(AEbene + 1));
          VerarbeitePaar(kindNummer, partnerNummer, AEbene + 1);
        end;
      end;
    finally
      kinder.Free;
    end;
  end;

  procedure VerarbeiteStartpartner(AStartNummer: Integer);
  var
    partnerKetteStart: string;
    i, anzahlPartner, partnerNummer: Integer;
  begin
    partnerKetteStart := Partnerliste(AStartNummer);
    anzahlPartner := AFormatRegeln.Anzahl(partnerKetteStart);
    for i := 1 to anzahlPartner do
    begin
      partnerNummer := AFormatRegeln.Nummer(partnerKetteStart, i);
      ZeilePartner(partnerNummer, partnerKetteStart, i, '');
      VerarbeitePaar(AStartNummer, partnerNummer, 0);
    end;
  end;

begin
  if not ADaten.Suche(APersonen, [AStartNummer]) then
    raise Exception.Create(DMAusgewaehltePersonFehlt);
  AZeilen.Clear;
  APersonen6.Open;
  APersonen7.Open;
  AEhen4.Open;

  startperson.Name := APersonen.FieldByName('Name').AsString;
  startperson.Vornamen := APersonen.FieldByName('Vornamen').AsString;
  startperson.Beruf := APersonen.FieldByName('Beruf').AsString;
  startperson.Religion := APersonen.FieldByName('Religion').AsString;
  startperson.Gebtag := APersonen.FieldByName('Gebtag').AsString;
  startperson.Gebmonat := APersonen.FieldByName('Gebmonat').AsString;
  startperson.Gebjahr := APersonen.FieldByName('Gebjahr').AsString;
  startperson.Tauftag := APersonen.FieldByName('Tauftag').AsString;
  startperson.Taufmonat := APersonen.FieldByName('Taufmonat').AsString;
  startperson.Taufjahr := APersonen.FieldByName('Taufjahr').AsString;
  startperson.Sttag := APersonen.FieldByName('Sttag').AsString;
  startperson.Stmonat := APersonen.FieldByName('Stmonat').AsString;
  startperson.Stjahr := APersonen.FieldByName('Stjahr').AsString;
  AStartpersonFormatieren(startperson, zeilenText, ATitel, AUntertitel);
  AZeilen.Add(zeilenText);

  ADaten.Sortiere(AEhen4, soNummer);
  ADaten.Sortiere(APersonen7, soStandard);
  ADaten.Sortiere(APersonen6, soStandard);
  SetzeTable17KinderIndex(AGeschlecht);
  if ADaten.Suche(APersonen7, [AStartNummer]) then
    while Elternteil7.AsInteger = AStartNummer do
    begin
      if Fehlend7.AsInteger = 0 then
        ZeileAktuellePerson(AFormatRegeln.Einrueckung(1));
      APersonen7.Next;
      if APersonen7.Eof then
        Break;
    end;
  ADaten.Sortiere(APersonen7, soStandard);
  VerarbeiteStartpartner(AStartNummer);
end;

end.
