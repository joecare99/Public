unit AHNGeschachtelteNachfahrenScan;

interface

uses Classes, AHNDatenmodul, AHNGeschachtelteNachfahrenDaten;

procedure ErzeugeGeschachtelteNachfahren(ADaten: TDataModule2;
  AStartNummer: Integer; const AGeschlecht: string; AZeilen: TStrings;
  AStartpersonFormatieren: TGeschachtelteStartpersonFormatieren;
  APersonFormatieren: TGeschachteltePersonFormatieren;
  const AFormatRegeln: TGeschachtelteFormatRegeln;
  out ATitel, AUntertitel: string);

implementation

uses SysUtils, DB, AHNDatenSchema, AHNDatenmodulUIStrings;

procedure ErzeugeGeschachtelteNachfahren(ADaten: TDataModule2;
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
    ADaten.tblEhen4.IndexName := DSIndexNummer;
    if not ADaten.tblEhen4.FindKey([ANummer]) then Exit;
    while not ADaten.tblEhen4.Eof do
    begin
      if ADaten.tblEhen4Nummer.AsInteger <> ANummer then
        Break;
      if ADaten.tblEhen4Epnum.AsInteger > 0 then
      begin
        Partner.Nummer := ADaten.tblEhen4Epnum.AsInteger;
        Partner.Satag := ADaten.tblEhen4Satag.AsString;
        Partner.Samonat := ADaten.tblEhen4Samonat.AsString;
        Partner.Sajahr := ADaten.tblEhen4Sajahr.AsString;
        Partner.Saort := ADaten.tblEhen4Saort.AsString;
        Partner.Htag := ADaten.tblEhen4Htag.AsString;
        Partner.Hmonat := ADaten.tblEhen4Hmonat.AsString;
        Partner.Hjahr := ADaten.tblEhen4Hjahr.AsString;
        Partner.Verbindung := ADaten.tblEhen4Verbind.AsString;
        Result := AFormatRegeln.Ergaenzen(Result, Partner);
      end;
      ADaten.tblEhen4.Next;
    end;
  end;

  function LeseAktuellePerson: TGeschachteltePerson;
  begin
    Result.Name := ADaten.tblPersonen7Name.AsString;
    Result.Vornamen := ADaten.tblPersonen7Vornamen.AsString;
    Result.Gebtag := ADaten.tblPersonen7Gebtag.AsString;
    Result.Gebmonat := ADaten.tblPersonen7Gebmonat.AsString;
    Result.Gebjahr := ADaten.tblPersonen7Gebjahr.AsString;
    Result.Gebort := ADaten.tblPersonen7Gebort.AsString;
    Result.Tauftag := ADaten.tblPersonen7Tauftag.AsString;
    Result.Taufmonat := ADaten.tblPersonen7Taufmonat.AsString;
    Result.Taufjahr := ADaten.tblPersonen7Taufjahr.AsString;
    Result.Taufort := ADaten.tblPersonen7Taufort.AsString;
    Result.Sttag := ADaten.tblPersonen7Sttag.AsString;
    Result.Stmonat := ADaten.tblPersonen7Stmonat.AsString;
    Result.Stjahr := ADaten.tblPersonen7Stjahr.AsString;
    Result.Stort := ADaten.tblPersonen7Stort.AsString;
    Result.Begtag := ADaten.tblPersonen7Begtag.AsString;
    Result.Begmonat := ADaten.tblPersonen7Begmonat.AsString;
    Result.Begjahr := ADaten.tblPersonen7Begjahr.AsString;
    Result.Begort := ADaten.tblPersonen7Begort.AsString;
  end;

  procedure ZeileAktuellePerson(const AEinschub: string);
  begin
    AZeilen.Add(APersonFormatieren(LeseAktuellePerson, AEinschub, '', '', False));
  end;

  procedure ZeilePartner(ANummer: Integer; const AKette: string;
    AIndex: Integer; const AEinschub: string);
  begin
    ADaten.tblPersonen7.IndexName := '';
    if ADaten.tblPersonen7.FindKey([ANummer]) then
      AZeilen.Add(APersonFormatieren(LeseAktuellePerson, AEinschub,
        AFormatRegeln.Marke(AKette, AIndex),
        AFormatRegeln.Datum(AKette, AIndex), True));
  end;

  procedure SetzeTable17KinderIndex(const AGeschlecht: string);
  begin
    vaterIstElternteil := True;
    if UpperCase(AGeschlecht) = 'M' then
    begin
      ADaten.tblPersonen7.IndexName := DSIndexVater;
    end
    else if UpperCase(AGeschlecht) = 'W' then
    begin
      ADaten.tblPersonen7.IndexName := DSIndexMutter;
      vaterIstElternteil := False;
    end;
    if (UpperCase(AGeschlecht) <> 'M') and
       (UpperCase(AGeschlecht) <> 'W') then
      ADaten.tblPersonen7.IndexName := '';
  end;

  procedure SetzeTable9KinderIndex(const APartnerGeschlecht: string);
  begin
    if UpperCase(APartnerGeschlecht) = 'M' then
    begin
      ADaten.tblPersonen6.IndexName := DSIndexMutter;
      vaterIstElternteil := False;
    end
    else if UpperCase(APartnerGeschlecht) = 'W' then
    begin
      ADaten.tblPersonen6.IndexName := DSIndexVater;
      vaterIstElternteil := True;
    end;
  end;

  function Elternteil7: TIntegerField;
  begin
    if vaterIstElternteil then Result := ADaten.tblPersonen7Vater
    else Result := ADaten.tblPersonen7Mutter;
  end;

  function Fehlend7: TIntegerField;
  begin
    if vaterIstElternteil then Result := ADaten.tblPersonen7Mutter
    else Result := ADaten.tblPersonen7Vater;
  end;

  function Elternteil6: TIntegerField;
  begin
    if vaterIstElternteil then Result := ADaten.tblPersonen6Vater
    else Result := ADaten.tblPersonen6Mutter;
  end;

  function Fehlend6: TIntegerField;
  begin
    if vaterIstElternteil then Result := ADaten.tblPersonen6Mutter
    else Result := ADaten.tblPersonen6Vater;
  end;

  procedure FuegeEinelternKinderHinzu(ANummer, AEbene: Integer);
  var
    personGeschlecht: string;
  begin
    if not ADaten.tblPersonen7.FindKey([ANummer]) then
      Exit;
    personGeschlecht := UpperCase(ADaten.tblPersonen7Geschlecht.AsString);
    SetzeTable17KinderIndex(personGeschlecht);
    if ADaten.tblPersonen7.FindKey([ANummer]) then
      while Elternteil7.AsInteger = ANummer do
      begin
        if Fehlend7.AsInteger = 0 then
          ZeileAktuellePerson(AFormatRegeln.Einrueckung(AEbene));
        ADaten.tblPersonen7.Next;
        if ADaten.tblPersonen7.Eof then
          Break;
      end;
    ADaten.tblPersonen7.IndexName := '';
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
    if not ADaten.tblPersonen7.FindKey([APartnerNummer]) then
      Exit;
    partnerGeschlecht := UpperCase(ADaten.tblPersonen7Geschlecht.AsString);
    SetzeTable9KinderIndex(partnerGeschlecht);
    kinder := TStringList.Create;
    try
      if ADaten.tblPersonen6.FindKey([ANummer]) then
        while Elternteil6.AsInteger = ANummer do
        begin
          if Fehlend6.AsInteger = APartnerNummer then
            kinder.Add(IntToStr(ADaten.tblPersonen6Nummer.AsInteger));
          ADaten.tblPersonen6.Next;
          if ADaten.tblPersonen6.Eof then
            Break;
        end;

      for i := 0 to kinder.Count - 1 do
      begin
        kindNummer := StrToInt(kinder[i]);
        ADaten.tblPersonen7.IndexName := '';
        if not ADaten.tblPersonen7.FindKey([kindNummer]) then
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
  if not ADaten.tblPersonen.FindKey([AStartNummer]) then
    raise Exception.Create(DMAusgewaehltePersonFehlt);
  AZeilen.Clear;
  ADaten.tblPersonen6.Open;
  ADaten.tblPersonen7.Open;
  ADaten.tblEhen4.Open;

  startperson.Name := ADaten.tblPersonenName.AsString;
  startperson.Vornamen := ADaten.tblPersonenVornamen.AsString;
  startperson.Beruf := ADaten.tblPersonenBeruf.AsString;
  startperson.Religion := ADaten.tblPersonenReligion.AsString;
  startperson.Gebtag := ADaten.tblPersonenGebtag.AsString;
  startperson.Gebmonat := ADaten.tblPersonenGebmonat.AsString;
  startperson.Gebjahr := ADaten.tblPersonenGebjahr.AsString;
  startperson.Tauftag := ADaten.tblPersonenTauftag.AsString;
  startperson.Taufmonat := ADaten.tblPersonenTaufmonat.AsString;
  startperson.Taufjahr := ADaten.tblPersonenTaufjahr.AsString;
  startperson.Sttag := ADaten.tblPersonenSttag.AsString;
  startperson.Stmonat := ADaten.tblPersonenStmonat.AsString;
  startperson.Stjahr := ADaten.tblPersonenStjahr.AsString;
  AStartpersonFormatieren(startperson, zeilenText, ATitel, AUntertitel);
  AZeilen.Add(zeilenText);

  ADaten.tblEhen4.IndexName := DSIndexNummer;
  ADaten.tblPersonen7.IndexName := '';
  ADaten.tblPersonen6.IndexName := '';
  SetzeTable17KinderIndex(AGeschlecht);
  if ADaten.tblPersonen7.FindKey([AStartNummer]) then
    while Elternteil7.AsInteger = AStartNummer do
    begin
      if Fehlend7.AsInteger = 0 then
        ZeileAktuellePerson(AFormatRegeln.Einrueckung(1));
      ADaten.tblPersonen7.Next;
      if ADaten.tblPersonen7.Eof then
        Break;
    end;
  ADaten.tblPersonen7.IndexName := '';
  VerarbeiteStartpartner(AStartNummer);
end;

end.
