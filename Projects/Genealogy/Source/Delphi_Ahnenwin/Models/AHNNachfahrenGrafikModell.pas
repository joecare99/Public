unit AHNNachfahrenGrafikModell;

interface

uses AHNVerwandtschaftsLayout, AHNNachfahrenGrafikQuelle;

type
  TNachfahrenGrafikOptionen = record
    Proband, Generationen: Integer;
    Modus: AnsiString;
    MitBild: Boolean;
  end;
  TNachfahrenGrafikErgebnis = record
    Generation, NaechsteZeile, MaxSpalte: Integer;
  end;

procedure ErmittleNachfahrenGrafik(var ARaster: TChartRows;
  var ASlots: array of AnsiString; AQuelle: TNachfahrenGrafikQuelle;
  const AOptionen: TNachfahrenGrafikOptionen;
  out AErgebnis: TNachfahrenGrafikErgebnis);

implementation

uses SysUtils, AHNGrafikPersonenQuelle, AHNVerwandtschaftsFormat,
  AHNVerwandtschaftsRaster;

resourcestring
  SGrafikZuVielePersonen = 'Zu viele Personen fuer die Grafik.';

procedure ErmittleNachfahrenGrafik(var ARaster: TChartRows;
  var ASlots: array of AnsiString; AQuelle: TNachfahrenGrafikQuelle;
  const AOptionen: TNachfahrenGrafikOptionen;
  out AErgebnis: TNachfahrenGrafikErgebnis);
var
  Zeile, Spalte, Generation, Anzahl, Block, Nummer, HauptZeile,
    Partner, PartnerIndex, I: Integer;
  Kette, FolgeKette, Text, Pfad: AnsiString;
  Person: TGrafikPersonStammdaten;
  Kinder: TGrafikKinder;
  Direkte: TGrafikKindListe;

  procedure SchreibePerson(const APerson: TGrafikPersonStammdaten;
    APartnerzeile: Boolean);
  var
    J: Integer;
  begin
    if Zeile >= High(ARaster) then
      raise Exception.Create(SGrafikZuVielePersonen);
    ARaster[Zeile][2] := Zeile;
    ARaster[Zeile][3] := APerson.Nummer;
    if APartnerzeile then
    begin
      ARaster[Zeile][7] := 0;
      ARaster[Zeile][8] := 0;
      ARaster[Zeile][10] := HauptZeile;
      PShortString(PAnsiChar(@ARaster) + 408 * Zeile + 320)^ := '*';
      ARaster[Zeile][11] := Nummer;
      ARaster[Zeile][12] := PartnerIndex;
    end
    else if Zeile = 1 then
    begin
      ARaster[Zeile][7] := 0;
      ARaster[Zeile][8] := 0;
    end
    else
    begin
      ARaster[Zeile][7] := APerson.Vater;
      ARaster[Zeile][8] := APerson.Mutter;
    end;
    PShortString(PAnsiChar(@ARaster) + 408 * Zeile + 152)^ := Copy(APerson.ID, 1, 40);
    PShortString(PAnsiChar(@ARaster) + 408 * Zeile + 193)^ :=
      Copy(UpperCase(APerson.Geschlecht), 1, 40);
    if AOptionen.Modus = 'Nachgr1' then
    begin
      ARaster[Zeile][0] := Generation;
      ARaster[Zeile][1] := Spalte;
    end;
    if AOptionen.Modus = 'Nachgr2' then
    begin
      ARaster[Zeile][0] := Spalte;
      ARaster[Zeile][1] := Generation;
    end;
    if AOptionen.MitBild then
    begin
      Pfad := AQuelle.Bildpfad(APerson.Nummer);
      if Pfad <> '' then
        PShortString(PAnsiChar(@ARaster) + 408 * Zeile + 322)^ := Copy(Pfad, 1, 50);
    end;
    for J := 0 to 19 do ASlots[J] := '';
    ARaster[Zeile][5] := Generation;
    Inc(Zeile);
    Inc(Spalte);
    if Spalte > AErgebnis.MaxSpalte then AErgebnis.MaxSpalte := Spalte;
  end;

  procedure FuegeKinderHinzu;
  var
    J: Integer;
  begin
    Kinder := AQuelle.KinderZuPartner(Nummer, Person.Geschlecht);
    for J := 0 to High(Kinder) do
      if (Kinder[J].AndererElternteil = 0) or
        (Kinder[J].AndererElternteil = Partner) then
      begin
        FormatiereGrafikNummer(Kinder[J].Nummer, Text);
        if (Kinder[J].AndererElternteil <> 0) or (Pos(Text, FolgeKette) = 0) then
          FolgeKette := FolgeKette + Text;
      end;
  end;

begin
  AErgebnis.Generation := 1;
  AErgebnis.NaechsteZeile := 0;
  AErgebnis.MaxSpalte := 0;
  Zeile := 1;
  Spalte := 1;
  AQuelle.Standardindex;
  AQuelle.Positioniere(AOptionen.Proband);
  Person := AQuelle.AktuellePerson;
  FormatiereGrafikNummer(Person.Nummer, Kette);
  FolgeKette := '';
  Generation := 1;
  while Generation <= AOptionen.Generationen do
  begin
    Anzahl := Length(Kette) div 6;
    Block := 1;
    while Anzahl > 0 do
    begin
      Nummer := StrToInt(Copy(Kette, 6 * (Block - 1) + 1, 6));
      HauptZeile := Zeile;
      AQuelle.Positioniere(Nummer);
      Person := AQuelle.AktuellePerson;
      SchreibePerson(Person, False);
      if AQuelle.StarteVerbindungen(Nummer) then
      begin
        PartnerIndex := 0;
        while AQuelle.VerbindungAktiv(Nummer) do
        begin
          Inc(PartnerIndex);
          Partner := AQuelle.Partnernummer;
          AQuelle.Standardindex;
          if AQuelle.Positioniere(Partner) then
          begin
            Person := AQuelle.AktuellePerson;
            SchreibePerson(Person, True);
            FuegeKinderHinzu;
          end;
          AQuelle.NaechsteVerbindung;
        end;
      end;
      if Generation < AOptionen.Generationen then
      begin
        Direkte := AQuelle.DirekteKinder(Nummer);
        for I := 0 to High(Direkte) do
        begin
          FormatiereGrafikNummer(Direkte[I], Text);
          if (Direkte[I] > 0) and (Pos(Text, FolgeKette) = 0) then
            FolgeKette := FolgeKette + Text;
        end;
      end;
      Inc(Block);
      Dec(Anzahl);
    end;
    Kette := FolgeKette;
    FolgeKette := '';
    Inc(Generation);
    Spalte := 1;
    AErgebnis.NaechsteZeile := Zeile;
  end;
  AErgebnis.Generation := Generation;
  LoeseNachfahrenElternzeilenAuf(ARaster, AErgebnis.NaechsteZeile);
end;

end.
