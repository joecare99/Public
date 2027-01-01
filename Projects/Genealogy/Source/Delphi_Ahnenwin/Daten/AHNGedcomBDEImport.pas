unit AHNGedcomBDEImport;

interface

uses SysUtils, Classes, Contnrs, AHNGedcomBaum, AHNGedcomModell,
  AHNGedcomProtokoll;

type
  EBDEZeichenverlust = class(Exception);

  TGedcomImportErgebnis = class
  public
    Personen, Familien, Adoptionen, Hinweise, DatumsHinweise: Integer;
    Meldung: string;
    Protokoll: TGedcomProtokoll;
    constructor Create;
    destructor Destroy; override;
  end;

function ImportiereGedcomModell(ADokument: TGedcomDokument;
  AModell: TGedcomModell;
  AErlaubeBDEZeichenverlust: Boolean = False): TGedcomImportErgebnis;

implementation

uses Windows, DB, Variants, StrUtils, AHNDatenmodul, AHNHelpers,
  AHNVirtuelleFelder, AHNCodeCombo, AHNEheDaten, AHNImportExportUIStrings,
  AHNGedcomModellStrings, AHNFamilienname;

var
  FPersonen: TDataSet;
  FEhen: TDataSet;
  FAdoptionen: TDataSet;

procedure SicherstellenDaten;
begin
  if (FPersonen = nil) and (DataModule2 <> nil) then
  begin
    FPersonen := DataModule2.PersonenDataSet;
    FEhen := DataModule2.EhenDataSet;
    FAdoptionen := DataModule2.AdoptionenDataSet;
  end;
end;

constructor TGedcomImportErgebnis.Create;
begin
  inherited Create;
  Protokoll := TGedcomProtokoll.Create;
end;

destructor TGedcomImportErgebnis.Destroy;
begin
  Protokoll.Free;
  inherited Destroy;
end;

{$IFDEF UNICODE}
procedure PruefeLokaleZeichenkodierung(AModell: TGedcomModell);
  procedure PruefeText(const AText: string);
  var
    Ersatz: BOOL;
  begin
    if AText <> '' then
    begin
      Ersatz := False;
      if (WideCharToMultiByte(GetACP, WC_NO_BEST_FIT_CHARS, PWideChar(AText),
        Length(AText), nil, 0, nil, @Ersatz) = 0) or Ersatz then
        raise Exception.Create(
          'Die GEDCOM-Datei enthaelt Zeichen, die in der lokalen ' +
          'ANSI-Zeichenkodierung nicht darstellbar sind. Es wurden keine Daten importiert.');
    end;
  end;

  procedure PruefeListe(AListe: TStrings);
  var I: Integer;
  begin
    for I := 0 to AListe.Count - 1 do PruefeText(AListe[I]);
  end;

  procedure PruefeNotizen(AListe: TObjectList);
  var I: Integer; N: TGedcomNotiz;
  begin
    for I := 0 to AListe.Count - 1 do
    begin
      N := TGedcomNotiz(AListe[I]);
      PruefeText(N.Kontext);
      PruefeText(N.Text);
    end;
  end;

  procedure PruefeQuellen(AListe: TObjectList);
  var I: Integer; Q: TGedcomQuelle;
  begin
    for I := 0 to AListe.Count - 1 do
    begin
      Q := TGedcomQuelle(AListe[I]);
      PruefeText(Q.Kontext); PruefeText(Q.Typ); PruefeText(Q.Wert);
      PruefeText(Q.Titel); PruefeText(Q.Seite); PruefeText(Q.Anzeige);
    end;
  end;

  procedure PruefeFakten(AListe: TObjectList);
  var I: Integer; F: TGedcomFakt;
  begin
    for I := 0 to AListe.Count - 1 do
    begin
      F := TGedcomFakt(AListe[I]);
      PruefeText(F.Tag); PruefeText(F.Wert); PruefeText(F.Unterstruktur);
      PruefeText(F.AenderungsDatum); PruefeText(F.AenderungsZeit);
    end;
  end;

  procedure PruefeEreignisse(AListe: TObjectList);
  var I, J: Integer; E: TGedcomEreignis; O: TGedcomOrt;
    Ortsname: TGedcomOrtsname;
  begin
    for I := 0 to AListe.Count - 1 do
    begin
      E := TGedcomEreignis(AListe[I]);
      PruefeText(E.Tag); PruefeText(E.Typ); PruefeText(E.Datum);
      PruefeText(E.Ort); PruefeText(E.Quelle); PruefeText(E.Familie);
      PruefeText(E.AdoptivEltern); PruefeText(E.Beschreibung);
      PruefeText(E.Religion); PruefeText(E.OrtHinweis); PruefeText(E.Adresse);
      PruefeFakten(E.Todesursachen);
      PruefeNotizen(E.Notizen);
      O := E.Ortsdaten;
      if O <> nil then
      begin
        PruefeText(O.Name); PruefeText(O.Original); PruefeText(O.Kennung);
        PruefeText(O.PLZ); PruefeText(O.Gov); PruefeText(O.Breite);
        PruefeText(O.Laenge); PruefeText(O.Maid); PruefeText(O.Kreis);
        PruefeText(O.Bundesland); PruefeText(O.Staat);
        PruefeText(O.Regierungsbezirk);
        for J := 0 to O.Ortsnamen.Count - 1 do
        begin
          Ortsname := TGedcomOrtsname(O.Ortsnamen[J]);
          PruefeText(Ortsname.Wert);
          PruefeText(Ortsname.Sprache);
          PruefeText(Ortsname.Typ);
        end;
      end;
    end;
  end;
var
  I: Integer;
  P: TGedcomPerson;
  F: TGedcomFamilie;
begin
  for I := 0 to AModell.Personen.Count - 1 do
  begin
    P := TGedcomPerson(AModell.Personen[I]);
    PruefeText(P.Kennung); PruefeText(P.Name); PruefeText(P.Vornamen);
    PruefeText(P.Geschlecht); PruefeListe(P.AlternativeNamen);
    PruefeListe(P.OffeneAlias);
    PruefeFakten(P.Rufnamen); PruefeFakten(P.Spitznamen);
    PruefeNotizen(P.Notizen); PruefeFakten(P.Fakten);
    PruefeQuellen(P.Quellen); PruefeEreignisse(P.Ereignisse);
  end;
  for I := 0 to AModell.Familien.Count - 1 do
  begin
    F := TGedcomFamilie(AModell.Familien[I]);
    PruefeText(F.Kennung); PruefeText(F.Mann); PruefeText(F.Frau);
    PruefeListe(F.Kinder); PruefeNotizen(F.Notizen); PruefeFakten(F.Fakten);
    PruefeQuellen(F.Quellen); PruefeEreignisse(F.Ereignisse);
  end;
end;
{$ENDIF}

procedure KommentarErgaenzen(const AText: string);
var
  Virtuell, Sichtbar: string;
begin
  SicherstellenDaten;
  if AText = '' then Exit;
  TrenneKommentar(FPersonen.FieldByName('Kommentar').AsString, Virtuell, Sichtbar);
  if Sichtbar <> '' then Sichtbar := Sichtbar + #13#10#13#10;
  FPersonen.FieldByName('Kommentar').AsString :=
    KommentarMitText(FPersonen.FieldByName('Kommentar').AsString, Sichtbar + AText);
end;

procedure VirtuellenKommentarErgaenzen(const AText: string);
begin
  SicherstellenDaten;
  FPersonen.FieldByName('Kommentar').AsString :=
    KommentarVirtuellErgaenzen(FPersonen.FieldByName('Kommentar').AsString, AText);
end;

procedure NotizenInKommentar(ANotizen: TObjectList; const AFamilie: string);
var
  I, Phase: Integer;
  N: TGedcomNotiz;
  Ueberschrift, Text: string;
begin
  for Phase := 0 to 1 do
  for I := 0 to ANotizen.Count - 1 do
  begin
    N := TGedcomNotiz(ANotizen[I]);
    if N.Text = '' then Continue;
    if (AFamilie = '') and IstEreignis(N.Kontext) then Continue;
    if AFamilie = '' then
    begin
      if (N.Kontext = '') <> (Phase = 0) then Continue;
    end
    else if Phase <> 0 then Continue;
    Ueberschrift := '';
    if AFamilie <> '' then Ueberschrift := 'Familie';
    if N.Kontext <> '' then
    begin
      if Ueberschrift <> '' then Ueberschrift := Ueberschrift + ' ';
      Ueberschrift := Ueberschrift + N.Kontext;
    end;
    if Ueberschrift <> '' then
      Text := 'GEDCOM ' + Ueberschrift + ' NOTE:' + #13#10 + N.Text
    else
      Text := N.Text;
    if (AFamilie = '') and ((N.Kontext = '') or IstEreignis(N.Kontext)) then
      KommentarErgaenzen(Text)
    else
      VirtuellenKommentarErgaenzen(Text);
  end;
end;

function DatumAufteilen(const AE: TGedcomEreignis;
  out ATag, AMonat, AJahr: string): Boolean;
var
  OriginalSichern, Abbildbar: Boolean;
begin
  Abbildbar := GedcomDatumAufteilen(AE.Datum, ATag, AMonat, AJahr, OriginalSichern);
  Result := not Abbildbar or OriginalSichern;
end;

function DatumsNotiz(AE: TGedcomEreignis): string;
begin
  Result := 'GEDCOM ' + AE.Tag;
  if AE.Typ <> '' then Result := Result + ' TYPE ' + AE.Typ;
  Result := Result + ' DATE ' + AE.Datum;
end;

function EreignisHatPersonenfeld(const ATag: string): Boolean;
begin
  Result := SameText(ATag, 'BIRT') or SameText(ATag, 'BAPM') or
    SameText(ATag, 'BAP') or SameText(ATag, 'CHR') or
    SameText(ATag, 'DEAT') or SameText(ATag, 'BURI') or
    SameText(ATag, 'CREM') or SameText(ATag, 'RESI') or
    SameText(ATag, 'OCCU');
end;

function EreignisHatOrtsfeld(const ATag: string): Boolean;
begin
  Result := EreignisHatPersonenfeld(ATag) and not SameText(ATag, 'OCCU');
end;

function EreignisHatDatumsfeld(const ATag: string): Boolean;
begin
  Result := EreignisHatOrtsfeld(ATag) and not SameText(ATag, 'RESI');
end;

function EreignisUeberschrift(const ATag: string): string;
begin
  if SameText(ATag, 'EDUC') then Result := 'Ausbildung'
  else if SameText(ATag, 'OCCU') then Result := 'Beruf'
  else if SameText(ATag, 'BIRT') then Result := 'Geburt'
  else if SameText(ATag, 'CHR') or SameText(ATag, 'BAPM') or
    SameText(ATag, 'BAP') then Result := 'Taufe'
  else if SameText(ATag, 'DEAT') then Result := 'Tod'
  else if SameText(ATag, 'BURI') then Result := 'Bestattung'
  else if SameText(ATag, 'CREM') then Result := 'Ein'#228'scherung'
  else if SameText(ATag, 'RESI') then Result := 'Wohnort'
  else if SameText(ATag, 'ADOP') then Result := 'Adoption'
  else if SameText(ATag, 'CONF') then Result := 'Konfirmation'
  else if SameText(ATag, 'ORDN') then Result := 'Ordination'
  else if SameText(ATag, 'NATU') then Result := 'Einb'#252'rgerung'
  else if SameText(ATag, 'NATI') then Result := 'Nationalit'#228't'
  else if SameText(ATag, 'BARM') then Result := 'Bar Mizwa'
  else if SameText(ATag, 'BASM') then Result := 'Bat Mizwa'
  else if SameText(ATag, 'BLES') then Result := 'Segnung'
  else if SameText(ATag, 'CENS') then Result := 'Volksz'#228'hlung'
  else if SameText(ATag, 'CHRA') then Result := 'Erwachsenentaufe'
  else if SameText(ATag, 'FCOM') then Result := 'Erstkommunion'
  else if SameText(ATag, 'PROB') then Result := 'Nachlassverfahren'
  else if SameText(ATag, 'WILL') then Result := 'Testament'
  else if SameText(ATag, 'DSCR') then Result := 'Beschreibung'
  else if SameText(ATag, 'EMIG') then Result := 'Auswanderung'
  else if SameText(ATag, 'IMMI') then Result := 'Einwanderung'
  else if SameText(ATag, 'GRAD') then Result := 'Abschluss'
  else if SameText(ATag, 'RETI') then Result := 'Ruhestand'
  else Result := 'Ereignis (' + ATag + ')';
end;

function DatumsteilFuerText(const AWert: string): string;
const
  Monate: array[1..12] of string =
    ('JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC');
  Monatsnamen: array[1..12] of string =
    ('Januar', 'Februar', 'M'#228'rz', 'April', 'Mai', 'Juni', 'Juli',
     'August', 'September', 'Oktober', 'November', 'Dezember');
var
  Teile: TStringList;
  I, M, Zahl: Integer;
begin
  Result := Trim(AWert);
  Teile := TStringList.Create;
  try
    ExtractStrings([' '], [], PChar(Result), Teile);
    if (Teile.Count < 2) or (Teile.Count > 3) then Exit;
    if not TryStrToInt(Teile[Teile.Count - 1], Zahl) then Exit;
    M := 0;
    for I := Low(Monate) to High(Monate) do
      if SameText(Teile[Teile.Count - 2], Monate[I]) then M := I;
    if M = 0 then Exit;
    if (Teile.Count = 3) and not TryStrToInt(Teile[0], Zahl) then Exit;
    Result := Monatsnamen[M] + ' ' + Teile[Teile.Count - 1];
    if Teile.Count = 3 then Result := Teile[0] + '. ' + Result;
  finally
    Teile.Free;
  end;
end;

function ZeitraumFuerText(const AWert: string): string;
var
  S, Gross, Erstes, Zweites: string;
  P: Integer;
begin
  S := Trim(AWert);
  Gross := UpperCase(S);
  Result := DatumsteilFuerText(S);
  if Copy(Gross, 1, 5) = 'FROM ' then
  begin
    P := Pos(' TO ', Gross);
    if P > 0 then
    begin
      Erstes := Trim(Copy(S, 6, P - 6));
      Zweites := Trim(Copy(S, P + 4, MaxInt));
      if (Erstes <> '') and (Zweites <> '') then
        Result := 'von ' + DatumsteilFuerText(Erstes) +
          ' bis ' + DatumsteilFuerText(Zweites);
    end
    else if Length(S) > 5 then
      Result := 'ab ' + DatumsteilFuerText(Copy(S, 6, MaxInt));
  end
  else if Copy(Gross, 1, 4) = 'BET ' then
  begin
    P := Pos(' AND ', Gross);
    if P > 0 then
    begin
      Erstes := Trim(Copy(S, 5, P - 5));
      Zweites := Trim(Copy(S, P + 5, MaxInt));
      if (Erstes <> '') and (Zweites <> '') then
        Result := 'zwischen ' + DatumsteilFuerText(Erstes) +
          ' und ' + DatumsteilFuerText(Zweites);
    end;
  end;
end;

function FamilienWohnortText(AE: TGedcomEreignis;
  AQuellen: TObjectList): string;
var
  I: Integer;
  S, Datum: string;
  N: TGedcomNotiz;
  Q: TGedcomQuelle;
  procedure Ergaenzen(const AWert: string);
  begin
    if Trim(AWert) = '' then Exit;
    if Result <> '' then Result := Result + '; ';
    Result := Result + AWert;
  end;
begin
  Result := '';
  Datum := Trim(AE.Datum);
  if SameText(Copy(Datum, 1, 4), 'AFT ') then
    Ergaenzen('nach ' + DatumsteilFuerText(Copy(Datum, 5, MaxInt)))
  else if SameText(Copy(Datum, 1, 4), 'BEF ') then
    Ergaenzen('vor ' + DatumsteilFuerText(Copy(Datum, 5, MaxInt)))
  else if SameText(Copy(Datum, 1, 3), 'TO ') then
    Ergaenzen('bis ' + DatumsteilFuerText(Copy(Datum, 4, MaxInt)))
  else
    Ergaenzen(ZeitraumFuerText(Datum));
  if (Trim(AE.Beschreibung) <> '') and
    not SameText(Trim(AE.Beschreibung), 'Y') then
    Ergaenzen(AE.Beschreibung);
  if (AE.Typ <> '') and not SameText(Trim(AE.Typ), 'Wohnort der Familie') then
    Ergaenzen(AE.Typ);
  if AE.Ort <> '' then Ergaenzen('Ort: ' + AE.Ort);
  if AE.Adresse <> '' then Ergaenzen('Adresse: ' + AE.Adresse);
  for I := 0 to AE.Notizen.Count - 1 do
  begin
    N := TGedcomNotiz(AE.Notizen[I]);
    if N.Kontext = '' then Ergaenzen(N.Text);
  end;
  for I := 0 to AQuellen.Count - 1 do
  begin
    Q := TGedcomQuelle(AQuellen[I]);
    if (Q.Ereignis <> AE) or (Q.Titel = '') then Continue;
    S := 'Quelle: ' + Q.Titel;
    if Q.Seite <> '' then S := S + ', Fundstelle: ' + Q.Seite;
    Ergaenzen(S);
  end;
end;

procedure EreignisnotizenInKommentar(AEreignisse, AQuellen: TObjectList);
var
  I, J, K, Anzahl: Integer;
  E, Aktuell: TGedcomEreignis;
  N: TGedcomNotiz;
  Q: TGedcomQuelle;
  Tags: TStringList;
  Abschnitt, Eintrag, Kopf, Tag, Monat, Jahr: string;

  procedure KopfErgaenzen(const S: string);
  begin
    if Trim(S) = '' then Exit;
    if Kopf <> '' then Kopf := Kopf + '; ';
    Kopf := Kopf + S;
  end;
begin
  Tags := TStringList.Create;
  try
    for I := 0 to AEreignisse.Count - 1 do
    begin
      E := TGedcomEreignis(AEreignisse[I]);
      if Tags.IndexOf(UpperCase(E.Tag)) >= 0 then Continue;
      Tags.Add(UpperCase(E.Tag));
      Abschnitt := '';
      Anzahl := 0;
      for J := 0 to AEreignisse.Count - 1 do
        if SameText(EreignisZielfeld(E.Tag),
          EreignisZielfeld(TGedcomEreignis(AEreignisse[J]).Tag)) then
          Inc(Anzahl);
      for J := I to AEreignisse.Count - 1 do
      begin
        Aktuell := TGedcomEreignis(AEreignisse[J]);
        if not SameText(E.Tag, Aktuell.Tag) then Continue;
        Kopf := '';
        if not EreignisHatPersonenfeld(Aktuell.Tag) then
        begin
          if Aktuell.Datum <> '' then KopfErgaenzen(ZeitraumFuerText(Aktuell.Datum));
          if (Trim(Aktuell.Beschreibung) <> '') and
            not SameText(Trim(Aktuell.Beschreibung), 'Y') then
          begin
            if Kopf <> '' then Kopf := Kopf + ' ';
            Kopf := Kopf + Aktuell.Beschreibung;
          end;
          if Aktuell.Typ <> '' then KopfErgaenzen(Aktuell.Typ);
          if Aktuell.Ort <> '' then KopfErgaenzen('Ort: ' + Aktuell.Ort);
        end
        else
        begin
          if (Trim(Aktuell.Beschreibung) <> '') and
            not SameText(Trim(Aktuell.Beschreibung), 'Y') and
            (not SameText(Aktuell.Tag, 'OCCU') or (Anzahl > 1)) then
            KopfErgaenzen(Aktuell.Beschreibung);
          if (Aktuell.Datum <> '') and
            ((Anzahl > 1) or (not EreignisHatDatumsfeld(Aktuell.Tag)) or
             DatumAufteilen(Aktuell, Tag, Monat, Jahr)) then
            KopfErgaenzen('Datum: ' + Aktuell.Datum);
          if ((Anzahl > 1) or not EreignisHatOrtsfeld(Aktuell.Tag)) and
            (Aktuell.Ort <> '') and (Aktuell.OrtHinweis = '') then
            KopfErgaenzen('Ort: ' + Aktuell.Ort);
        end;
        if Aktuell.Adresse <> '' then
          KopfErgaenzen('Adresse: ' + Aktuell.Adresse);
        if Aktuell.OrtHinweis <> '' then KopfErgaenzen(Aktuell.OrtHinweis);
        if Aktuell.Religion <> '' then
          KopfErgaenzen('Bekenntnis: ' + Aktuell.Religion);
        Eintrag := Kopf;
        for K := 0 to Aktuell.Notizen.Count - 1 do
        begin
          N := TGedcomNotiz(Aktuell.Notizen[K]);
          if (N.Kontext <> '') or (N.Text = '') then Continue;
          if Eintrag <> '' then Eintrag := Eintrag + ', ';
          Eintrag := Eintrag + N.Text;
        end;
        for K := 0 to AQuellen.Count - 1 do
        begin
          Q := TGedcomQuelle(AQuellen[K]);
          if (Q.Ereignis <> Aktuell) or (Q.Anzeige = '') then Continue;
          if Eintrag <> '' then Eintrag := Eintrag + ', ';
          Eintrag := Eintrag + Q.Anzeige;
        end;
        if Eintrag = '' then Continue;
        if Abschnitt <> '' then Abschnitt := Abschnitt + #13#10;
        Abschnitt := Abschnitt + Eintrag;
      end;
      if Abschnitt <> '' then
        KommentarErgaenzen(EreignisUeberschrift(E.Tag) + ':' + #13#10 + Abschnitt);
    end;
  finally
    Tags.Free;
  end;
end;

procedure PersonenAdressenInKommentar(AFakten: TObjectList);
var
  I: Integer;
  Fakt: TGedcomFakt;
  Zeilen: TStringList;
  Abschnitt: string;
begin
  Zeilen := TStringList.Create;
  try
    for I := 0 to AFakten.Count - 1 do
    begin
      Fakt := TGedcomFakt(AFakten[I]);
      if SameText(Fakt.Tag, 'ADDR') and (Trim(Fakt.Wert) <> '') and
        (Zeilen.IndexOf(Fakt.Wert) < 0) then
        Zeilen.Add(Fakt.Wert);
    end;
    if Zeilen.Count = 0 then Exit;
    Abschnitt := 'Adresse:';
    for I := 0 to Zeilen.Count - 1 do
      Abschnitt := Abschnitt + #13#10 + Zeilen[I];
    KommentarErgaenzen(Abschnitt);
  finally
    Zeilen.Free;
  end;
end;

function FaktNotiz(AFakt: TGedcomFakt): string;
begin
  Result := 'GEDCOM ' + UpperCase(AFakt.Tag) + ':';
  if AFakt.Wert <> '' then Result := Result + ' ' + AFakt.Wert;
  Result := Result + AFakt.Unterstruktur;
end;

procedure FaktInPersonSchreiben(AFakt: TGedcomFakt;
  AErgebnis: TGedcomImportErgebnis);
var
  Besitz, Kuerzel, Zeit: string;
begin
  SicherstellenDaten;
  if SameText(AFakt.Tag, 'ADDR') then
    Exit
  else if SameText(AFakt.Tag, 'UID') or SameText(AFakt.Tag, '_UID') then
    VirtuellenKommentarErgaenzen('UID: ' + AFakt.Wert + AFakt.Unterstruktur)
  else if SameText(AFakt.Tag, 'TITL') then
    VirtuellenKommentarErgaenzen('Titel: ' + AFakt.Wert + AFakt.Unterstruktur)
  else if SameText(AFakt.Tag, 'CHAN') then
  begin
    Zeit := Trim(AFakt.AenderungsDatum);
    if Trim(AFakt.AenderungsZeit) <> '' then
    begin
      if Zeit <> '' then Zeit := Zeit + ' ';
      Zeit := Zeit + Trim(AFakt.AenderungsZeit);
    end;
    if Zeit <> '' then
      VirtuellenKommentarErgaenzen('Letzte Aenderung: ' + Zeit +
        AFakt.Unterstruktur)
    else if (AFakt.Wert <> '') or (AFakt.Unterstruktur <> '') then
      VirtuellenKommentarErgaenzen('GEDCOM CHAN Angaben: ' + AFakt.Wert +
        AFakt.Unterstruktur);
  end
  else if SameText(AFakt.Tag, 'REFN') then
  begin
    if (FPersonen.FieldByName('IDNR').AsString = '') and (Trim(AFakt.Wert) <> '') then
      FPersonen.FieldByName('IDNR').AsString :=
        Copy(AFakt.Wert, 1, FPersonen.FieldByName('IDNR').Size)
    else
    begin
      KommentarErgaenzen(FaktNotiz(AFakt));
      Inc(AErgebnis.Hinweise);
      AErgebnis.Protokoll.Hinweis(AFakt.Knoten, 'Feld bereits belegt oder Wert leer; siehe Personenkommentar.');
      Exit;
    end;
    if (Length(AFakt.Wert) > FPersonen.FieldByName('IDNR').Size) or
      (AFakt.Unterstruktur <> '') then
    begin
      KommentarErgaenzen(FaktNotiz(AFakt));
      Inc(AErgebnis.Hinweise);
      AErgebnis.Protokoll.Hinweis(AFakt.Knoten, 'Wert oder Unterstruktur nur teilweise im Feld; siehe Personenkommentar.');
    end;
  end
  else if SameText(AFakt.Tag, 'PROP') then
  begin
    Besitz := StringReplace(AFakt.Wert, #13#10, ' ', [rfReplaceAll]);
    if (FPersonen.FieldByName('Hausname').AsString = '') and (Trim(Besitz) <> '') then
    begin
      FPersonen.FieldByName('Hausname').AsString :=
        Copy(Besitz, 1, FPersonen.FieldByName('Hausname').Size);
      if (Length(Besitz) > FPersonen.FieldByName('Hausname').Size) or
        (Besitz <> AFakt.Wert) or (AFakt.Unterstruktur <> '') then
      begin
        KommentarErgaenzen(FaktNotiz(AFakt));
        Inc(AErgebnis.Hinweise);
        AErgebnis.Protokoll.Hinweis(AFakt.Knoten, 'Besitzangabe nur teilweise im Feld; siehe Personenkommentar.');
      end;
    end
    else
    begin
      KommentarErgaenzen(FaktNotiz(AFakt));
      Inc(AErgebnis.Hinweise);
      AErgebnis.Protokoll.Hinweis(AFakt.Knoten, 'Besitzangabe nicht im Feld; siehe Personenkommentar.');
    end;
  end
  else if SameText(AFakt.Tag, 'RELI') then
  begin
    Kuerzel := BekenntnisKuerzel(AFakt.Wert);
    if (Kuerzel <> '') and (FPersonen.FieldByName('Religion').AsString = '') then
      FPersonen.FieldByName('Religion').AsString := Kuerzel
    else if (Kuerzel = '') or
      not SameText(FPersonen.FieldByName('Religion').AsString, Kuerzel) then
    begin
      KommentarErgaenzen(FaktNotiz(AFakt));
      Inc(AErgebnis.Hinweise);
      AErgebnis.Protokoll.Hinweis(AFakt.Knoten, 'Religion nicht im Feld; siehe Personenkommentar.');
      Exit;
    end;
    if AFakt.Unterstruktur <> '' then
    begin
      KommentarErgaenzen(FaktNotiz(AFakt));
      Inc(AErgebnis.Hinweise);
      AErgebnis.Protokoll.Hinweis(AFakt.Knoten, 'Unterstruktur nur im Personenkommentar.');
    end;
  end
  else if SameText(AFakt.Tag, 'NCHI') or SameText(AFakt.Tag, 'NMR') then
  begin
    KommentarErgaenzen(FaktNotiz(AFakt));
    Inc(AErgebnis.Hinweise);
    AErgebnis.Protokoll.Hinweis(AFakt.Knoten,
      'Angabe bleibt im sichtbaren Kommentar; kein entsprechendes Personenfeld.');
  end
  else if SameText(AFakt.Tag, 'ASSO') then
  begin
    KommentarErgaenzen(FaktNotiz(AFakt));
    Inc(AErgebnis.Hinweise);
    AErgebnis.Protokoll.Hinweis(AFakt.Knoten,
      'Bezugsperson und Beziehungstext bleiben im sichtbaren Kommentar; ' +
      'es wird keine Datenbankbeziehung angelegt.');
  end
  else if SameText(Copy(AFakt.Tag, 1, Length(GedNamensfaktPraefix)),
    GedNamensfaktPraefix) then
  begin
    KommentarErgaenzen(FaktNotiz(AFakt));
    Inc(AErgebnis.Hinweise);
    AErgebnis.Protokoll.Hinweis(AFakt.Knoten,
      'Namensbestandteil nicht als Fachfeld; mit Namenskontext im sichtbaren Kommentar erhalten.');
  end
  else
  begin
    Inc(AErgebnis.Hinweise);
    AErgebnis.Protokoll.Hinweis(AFakt.Knoten, 'Personenangabe nicht in ein Feld uebernommen.');
  end;
end;

function PersonenNummer(ANummern: TStrings; const AKennung: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  if AKennung = '' then Exit;
  for I := 0 to ANummern.Count - 1 do
    if SameText(ANummern.Names[I], AKennung) then
    begin
      Result := StrToIntDef(ANummern.ValueFromIndex[I], 0);
      Exit;
    end;
end;

function AdoptionVorhanden(ANummer: Integer): Boolean;
begin
  SicherstellenDaten;
  Result := False;
  FAdoptionen.First;
  while not FAdoptionen.Eof do
  begin
    if FAdoptionen.FieldByName('Nummer').AsInteger = ANummer then
    begin
      Result := True;
      Exit;
    end;
    FAdoptionen.Next;
  end;
end;

procedure TextfaktenInFeld(AListe: TObjectList; AFeld: TField;
  const ABezeichnung: string; AErgebnis: TGedcomImportErgebnis);
var
  I: Integer;
  Fakt: TGedcomFakt;
  Wert, Einzeilig, Grund: string;
begin
  for I := 0 to AListe.Count - 1 do
  begin
    Fakt := TGedcomFakt(AListe[I]);
    Wert := Trim(Fakt.Wert);
    if Wert = '' then Continue;
    Einzeilig := StringReplace(Wert, #13#10, ' ', [rfReplaceAll]);
    Grund := '';
    if Trim(AFeld.AsString) = '' then
    begin
      if Length(Einzeilig) > AFeld.Size then
        Grund := ABezeichnung + ' zu lang fuer das Feld; Original im Personenkommentar.'
      else
      begin
        AFeld.AsString := Einzeilig;
        if Einzeilig <> Wert then
          Grund := ABezeichnung + ' im Feld einzeilig; Original im Personenkommentar.';
      end;
    end
    else if not SameText(AFeld.AsString, Einzeilig) then
      Grund := ABezeichnung + ' nicht im bereits belegten Feld; Original im Personenkommentar.'
    else if Einzeilig <> Wert then
      Grund := ABezeichnung + ' im Feld einzeilig; Original im Personenkommentar.';
    if Grund <> '' then
    begin
      KommentarErgaenzen('GEDCOM ' + UpperCase(Fakt.Tag) + ': ' + Wert);
      Inc(AErgebnis.Hinweise);
      AErgebnis.Protokoll.Hinweis(Fakt.Knoten, Grund);
    end;
  end;
end;

procedure EreignisInPersonSchreiben(const AE: TGedcomEreignis;
  const AKennung, AOrt: string; AErgebnis: TGedcomImportErgebnis);
var
  Tag, Monat, Jahr: string;

  procedure DatumWennLeer(ATagFeld, AMonatFeld, AJahrFeld: TField);
  begin
    if (ATagFeld.AsString <> '') or (AMonatFeld.AsString <> '') or
      (AJahrFeld.AsString <> '') then Exit;
    ATagFeld.AsString := Tag;
    AMonatFeld.AsString := Monat;
    AJahrFeld.AsString := Jahr;
  end;

  procedure OrtWennLeer(AOrtFeld: TField);
  begin
    if (AOrt <> '') and (AOrtFeld.AsString = '') then
      AOrtFeld.AsString := AOrt;
  end;

begin
  SicherstellenDaten;
  if (AE.Tag = 'BIRT') or (AE.Tag = 'BAPM') or (AE.Tag = 'BAP') or
    (AE.Tag = 'CHR') or SameText(AE.Tag, 'DEAT') or (AE.Tag = 'BURI') or
    (AE.Tag = 'CREM') then
    if DatumAufteilen(AE, Tag, Monat, Jahr) then
    begin
      Inc(AErgebnis.Hinweise);
      Inc(AErgebnis.DatumsHinweise);
      if AE.Knoten <> nil then
        AErgebnis.Protokoll.Hinweis(AE.Knoten.Kind('DATE'),
          'Datum nur teilweise oder nicht im Datumsfeld; Original im Personenkommentar.');
    end;
  if AE.Tag = 'BIRT' then
  begin
    DatumWennLeer(FPersonen.FieldByName('Gebtag'),
      FPersonen.FieldByName('Gebmonat'), FPersonen.FieldByName('Gebjahr'));
    OrtWennLeer(FPersonen.FieldByName('Gebort'));
  end
  else if (AE.Tag = 'BAPM') or (AE.Tag = 'BAP') or (AE.Tag = 'CHR') then
  begin
    DatumWennLeer(FPersonen.FieldByName('Tauftag'),
      FPersonen.FieldByName('Taufmonat'), FPersonen.FieldByName('Taufjahr'));
    OrtWennLeer(FPersonen.FieldByName('Taufort'));
  end
  else if SameText(AE.Tag, 'DEAT') then
  begin
    DatumWennLeer(FPersonen.FieldByName('Sttag'),
      FPersonen.FieldByName('Stmonat'), FPersonen.FieldByName('Stjahr'));
    OrtWennLeer(FPersonen.FieldByName('Stort'));
    TextfaktenInFeld(AE.Todesursachen, FPersonen.FieldByName('Todesurs'),
      'Todesursache', AErgebnis);
  end
  else if (AE.Tag = 'BURI') or (AE.Tag = 'CREM') then
  begin
    DatumWennLeer(FPersonen.FieldByName('Begtag'),
      FPersonen.FieldByName('Begmonat'), FPersonen.FieldByName('Begjahr'));
    OrtWennLeer(FPersonen.FieldByName('Begort'));
  end
  else if AE.Tag = 'RESI' then
  begin
    OrtWennLeer(FPersonen.FieldByName('Lebensort'));
  end
  else if AE.Tag = 'OCCU' then
  begin
    if FPersonen.FieldByName('Beruf').AsString = '' then
      FPersonen.FieldByName('Beruf').AsString := AE.Beschreibung;
  end;
end;

function HatAnsiZeichenverlust(AKnoten: TGedcomKnoten): Boolean;
var
  I: Integer;
  {$IFDEF UNICODE}
  Ersatz: BOOL;
  {$ENDIF}
begin
  Result := False;
  if AKnoten.Zeilennummer > 0 then
  begin
    {$IFDEF UNICODE}
    Ersatz := False;
    if (AKnoten.Original <> '') and
      ((WideCharToMultiByte(GetACP, WC_NO_BEST_FIT_CHARS,
        PWideChar(AKnoten.Original), Length(AKnoten.Original),
        nil, 0, nil, @Ersatz) = 0) or Ersatz) then Result := True;
    {$ELSE}
    Result := UTF8Encode(WideString(AKnoten.Original)) <> AKnoten.OriginalUtf8;
    {$ENDIF}
  end;
  if Result then Exit;
  for I := 0 to AKnoten.KindAnzahl - 1 do
    if HatAnsiZeichenverlust(AKnoten.Kindelemente[I]) then
    begin
      Result := True;
      Exit;
    end;
end;

procedure NamenUebernehmen(APerson: TGedcomPerson;
  AErgebnis: TGedcomImportErgebnis);
var
  I: Integer;
  Wert, Neu, Familienname: string;
  Feld: TField;
begin
  SicherstellenDaten;
  for I := 0 to APerson.AlternativeNamen.Count - 1 do
  begin
    Wert := APerson.AlternativeNamen[I];
    if SameText(Wert, Trim(APerson.Vornamen + ' ' + APerson.Name)) then Continue;
    Neu := FPersonen.FieldByName('Namex').AsString;
    if Neu <> '' then Neu := Neu + '; ';
    Neu := Neu + Wert;
    if Length(Neu) <= FPersonen.FieldByName('Namex').Size then
      FPersonen.FieldByName('Namex').AsString := Neu
    else
    begin
      KommentarErgaenzen('GEDCOM weiterer Name: ' + Wert);
      Inc(AErgebnis.Hinweise);
      AErgebnis.Protokoll.Hinweis(APerson.Knoten,
        'Weiterer Name passt nicht ins Feld; siehe Personenkommentar.');
    end;
  end;
  for I := 0 to APerson.OffeneAlias.Count - 1 do
  begin
    Inc(AErgebnis.Hinweise);
    AErgebnis.Protokoll.Hinweis(APerson.Knoten,
      'Namensverweis nicht aufloesbar: ' + APerson.OffeneAlias[I]);
  end;
  Familienname := '';
  for I := 0 to APerson.Familiennamen.Count - 1 do
  begin
    Wert := Trim(APerson.Familiennamen[I]);
    if (Wert = '') or (Pos(';' + UpperCase(Wert) + ';',
      ';' + UpperCase(Familienname) + ';') > 0) then Continue;
    if Familienname <> '' then Familienname := Familienname + '; ';
    Familienname := Familienname + Wert;
  end;
  if Familienname = '' then Exit;
  Feld := FPersonen.FieldByName('Namex');
  Neu := Feld.AsString;
  if APerson.Name = '' then
    Neu := SetzeNamexFamilienname(Neu + ' (' + Familienname + ')',
      Familienname)
  else
    Neu := SetzeNamexFamilienname(Neu, Familienname);
  if Length(Neu) > Feld.Size then
  begin
    Feld.AsString := KuerzeNamex(Neu, Feld.Size);
    KommentarErgaenzen('GEDCOM NAME TYPE married: ' + Familienname);
    Inc(AErgebnis.Hinweise);
    AErgebnis.Protokoll.Hinweis(APerson.Knoten,
      'Familienname passt nur teilweise ins Feld; der Originalwert steht im Personenkommentar.');
  end
  else
    Feld.AsString := Neu;
end;

procedure QuelleAnlegen(ATabelle: TDataSet; const ATitel: string);
begin
  if (ATitel = '') or (Length(ATitel) > ATabelle.FieldByName('Titel').Size) then
    Exit;
  if not TDataModule2.DataSetFindKey(ATabelle, [ATitel]) then
  begin
    ATabelle.Append;
    ATabelle.FieldByName('Titel').AsString := ATitel;
    ATabelle.Post;
  end;
end;

procedure QuellenUebernehmen(AQuellen: TObjectList; AFamilie: Boolean;
  ATabelle: TDataSet; ANotizen, AWeitereNotizen: TStrings; AErgebnis: TGedcomImportErgebnis;
  AZaehlen, OhneFeld: Boolean);
var
  I: Integer;
  Q: TGedcomQuelle;
  Feld: TField;
  Titel, Notiz: string;
  Ziel: TStrings;
  procedure HinweisSpeichern;
  begin
    if not AFamilie and (Q.Ereignis <> nil) then
    begin
      if Q.Titel <> '' then Q.Anzeige := 'Quelle: ' + Q.Titel
      else Q.Anzeige := 'Quelle: Titel unbekannt';
      if Q.Seite <> '' then Q.Anzeige := Q.Anzeige + ', Fundstelle: ' + Q.Seite;
    end
    else
      Ziel.Add(Notiz);
  end;
begin
  SicherstellenDaten;
  for I := 0 to AQuellen.Count - 1 do
  begin
    Q := TGedcomQuelle(AQuellen[I]);
    Q.Anzeige := '';
    Ziel := ANotizen;
    if not AFamilie and (Q.Kontext <> '') and
      not IstEreignis(Q.Kontext) then Ziel := AWeitereNotizen;
    Feld := nil;
    if OhneFeld then
      Feld := nil
    else if AFamilie then
    begin
      if Q.Kontext = 'MARR' then
      begin
        if SameText(Q.Typ, 'CIVIL') then Feld := FEhen.FieldByName('Saqu')
        else Feld := FEhen.FieldByName('Hqu');
      end
      else if (Q.Kontext = 'DIV') or (Q.Kontext = 'DIVF') then
        Feld := FEhen.FieldByName('Schqu');
    end
    else if (Q.Kontext = '') or (Q.Kontext = 'NAME') then
      Feld := FPersonen.FieldByName('Quelle')
    else if Q.Kontext = 'BIRT' then Feld := FPersonen.FieldByName('Quelleg')
    else if (Q.Kontext = 'BAPM') or (Q.Kontext = 'BAP') or (Q.Kontext = 'CHR') then
      Feld := FPersonen.FieldByName('Quellet')
    else if Q.Kontext = 'DEAT' then Feld := FPersonen.FieldByName('Quelles')
    else if (Q.Kontext = 'BURI') or (Q.Kontext = 'CREM') then
      Feld := FPersonen.FieldByName('Quelleb');
    Titel := Trim(Q.Titel);
    QuelleAnlegen(ATabelle, Titel);
    Notiz := 'GEDCOM ';
    if Q.Kontext <> '' then Notiz := Notiz + Q.Kontext + ' ';
    Notiz := Notiz + 'SOUR';
    if Q.Titel <> '' then Notiz := Notiz + ' ' + Q.Titel
    else Notiz := Notiz + ' [Titel unbekannt]';
    if Q.Seite <> '' then Notiz := Notiz + ' PAGE ' + Q.Seite;
    if Q.Aufgeloest and (Feld <> nil) and (Feld.AsString = '') and
      (Length(Titel) <= ATabelle.FieldByName('Titel').Size) and
      (Length(Titel) <= Feld.Size) then
    begin
      Feld.AsString := Titel;
      if Q.Seite <> '' then HinweisSpeichern;
    end
    else
    begin
      HinweisSpeichern;
      if AZaehlen then
      begin
        Inc(AErgebnis.Hinweise);
        AErgebnis.Protokoll.Hinweis(Q.Knoten,
          'Quelle nicht im vorgesehenen Feld; ggf. im Kommentar.');
      end;
    end;
  end;
end;

function OrtsnamenKommentar(AOrt: TGedcomOrt): string;
var
  I: Integer;
  Ortsname: TGedcomOrtsname;
  Einordnung: string;
begin
  Result := '';
  for I := 0 to AOrt.Ortsnamen.Count - 1 do
  begin
    Ortsname := TGedcomOrtsname(AOrt.Ortsnamen[I]);
    Einordnung := Ortsname.Typ;
    if Ortsname.Sprache <> '' then
    begin
      if Einordnung <> '' then Einordnung := Einordnung + ' / ';
      Einordnung := Einordnung + Ortsname.Sprache;
    end;
    if Einordnung <> '' then Einordnung := Einordnung + ': ';
    if Result = '' then Result := 'GEDCOM Ortsnamen:';
    Result := Result + #13#10 + '  ' + Einordnung + Ortsname.Wert;
  end;
end;

function OrtUebernehmen(AE: TGedcomEreignis; ATabelle: TDataSet;
  ANotizen, AWeitereNotizen: TStrings; AErgebnis: TGedcomImportErgebnis;
  AZaehlen, AInFeld, AAlsGruppe: Boolean): string;
var
  O: TGedcomOrt;
  Konflikt, NichtErgaenzt: Boolean;
  Zusatz: string;
  function KoordinateGleich(const A, B: string): Boolean;
  var
    X, Y: Extended;
    S, T: string;
  begin
    Result := SameText(A, B);
    if Result or (Length(A) < 2) or (Length(B) < 2) or
      not SameText(Copy(A, 1, 1), Copy(B, 1, 1)) then Exit;
    S := StringReplace(Copy(A, 2, MaxInt), '.', DecimalSeparator, [rfReplaceAll]);
    T := StringReplace(Copy(B, 2, MaxInt), '.', DecimalSeparator, [rfReplaceAll]);
    Result := TryStrToFloat(S, X) and TryStrToFloat(T, Y) and
      (Abs(X - Y) < 0.0000001);
  end;
  procedure WertSetzen(const AFeld, AWert: string);
  begin
    if AWert = '' then Exit;
    if Length(AWert) <= ATabelle.FieldByName(AFeld).Size then
      ATabelle.FieldByName(AFeld).AsString := AWert
    else Konflikt := True;
  end;
  procedure WertPruefen(const AFeld, AWert: string);
  begin
    if (AWert <> '') and (ATabelle.FieldByName(AFeld).AsString = '') then
      NichtErgaenzt := True;
    if (AWert <> '') and (ATabelle.FieldByName(AFeld).AsString <> '') then
      if (AFeld = 'Bg') or (AFeld = 'Lg') then
      begin
        if not KoordinateGleich(ATabelle.FieldByName(AFeld).AsString, AWert) then
          Konflikt := True;
      end
      else if not SameText(ATabelle.FieldByName(AFeld).AsString, AWert) then
        Konflikt := True;
  end;
begin
  Result := '';
  AE.OrtHinweis := '';
  O := AE.Ortsdaten;
  if O = nil then Exit;
  Konflikt := False;
  NichtErgaenzt := False;
  if (O.Name = '') or (Length(O.Name) > ATabelle.FieldByName('Ort').Size) then
    Konflikt := True
  else if TDataModule2.DataSetFindKey(ATabelle, [O.Name]) then
  begin
    WertPruefen('PLZ', O.PLZ);
    WertPruefen('Gov', O.Gov);
    WertPruefen('Bg', O.Breite);
    WertPruefen('Lg', O.Laenge);
    WertPruefen('Maid', O.Maid);
    WertPruefen('Lkr', O.Kreis);
    WertPruefen('Bland', O.Bundesland);
    WertPruefen('Land', O.Staat);
    WertPruefen('RegBez', O.Regierungsbezirk);
  end
  else
  begin
    ATabelle.Append;
    ATabelle.FieldByName('Ort').AsString := O.Name;
    WertSetzen('PLZ', O.PLZ);
    WertSetzen('Gov', O.Gov);
    WertSetzen('Bg', O.Breite);
    WertSetzen('Lg', O.Laenge);
    WertSetzen('Maid', O.Maid);
    WertSetzen('Lkr', O.Kreis);
    WertSetzen('Bland', O.Bundesland);
    WertSetzen('Land', O.Staat);
    WertSetzen('RegBez', O.Regierungsbezirk);
    ATabelle.Post;
  end;
  if not Konflikt then Result := O.Name
  else if AZaehlen then
  begin
    Inc(AErgebnis.Hinweise);
    if AE.Knoten <> nil then
      AErgebnis.Protokoll.Hinweis(AE.Knoten.Kind('PLAC'),
        'Ort nicht vollstaendig in Orts- oder Personenfelder uebernommen.');
  end;
  if Konflikt and AInFeld and AAlsGruppe then
    AE.OrtHinweis := 'Ort: ' + O.Original
  else if (Konflikt and AInFeld) or (not AInFeld and not AAlsGruppe) then
    ANotizen.Add('GEDCOM ' + AE.Tag + ' PLAC ' + O.Original);
  if AInFeld and not Konflikt and (O.Original <> O.Name) then
    AWeitereNotizen.Add('GEDCOM ' + AE.Tag + ' PLAC ' + O.Original);
  if O.Ortsnamen.Count > 0 then
  begin
    Zusatz := OrtsnamenKommentar(O);
    if AWeitereNotizen.IndexOf(Zusatz) < 0 then
      AWeitereNotizen.Add(Zusatz);
  end;
  if O.ReferenzFehlt and AZaehlen then
  begin
    Inc(AErgebnis.Hinweise);
    if AE.Knoten <> nil then
      AErgebnis.Protokoll.Hinweis(AE.Knoten.Kind('PLAC'),
        'Ortsverweis nicht aufloesbar.');
  end;
  if NichtErgaenzt and AZaehlen and (AE.Knoten <> nil) then
    AErgebnis.Protokoll.Hinweis(AE.Knoten.Kind('PLAC'),
      'Vorhandener Ort wird nicht um die angegebenen Ortsdetails ergaenzt.');
end;

function ImportiereGedcomModell(ADokument: TGedcomDokument;
  AModell: TGedcomModell;
  AErlaubeBDEZeichenverlust: Boolean): TGedcomImportErgebnis;
var
  Nummern: TStringList;
  P: TGedcomPerson;
  F: TGedcomFamilie;
  B: TGedcomFamilienbezug;
  I, J, K, Hoechste, Mann, Frau, Kind, AdoptivVater, AdoptivMutter: Integer;
  Tag, Monat, Jahr: string;
  Adoption, HatAdoptivEreignis, BDEVerlust: Boolean;
  Rolle, Ortsname: string;
  Ereignis: TGedcomEreignis;
  QuellTabelle, OrtTabelle: TDataSet;
  Notizen, WeitereNotizen: TStringList;
  Zurueckgerollt: Boolean;
  Abbruchfehler: string;

  procedure AdoptivElternMerken(AVater, AMutter: Integer; const AKennung: string);
  begin
    if ((AVater > 0) and (AdoptivVater > 0) and (AdoptivVater <> AVater)) or
      ((AMutter > 0) and (AdoptivMutter > 0) and (AdoptivMutter <> AMutter)) then
    begin
      if DataModule2.PersonPositionieren(Kind) then
      begin
        FPersonen.Edit;
        KommentarErgaenzen('GEDCOM Adoption: weitere Adoptiveltern ' +
          IntToStr(AVater) + '/' + IntToStr(AMutter));
        FPersonen.Post;
      end;
      Inc(Result.Hinweise);
      Result.Protokoll.Hinweis(P.Knoten,
        'Weitere Adoptiveltern nicht in Adoptionsfelder uebernommen.');
    end;
    if (AdoptivVater = 0) and (AVater > 0) then AdoptivVater := AVater;
    if (AdoptivMutter = 0) and (AMutter > 0) then AdoptivMutter := AMutter;
  end;

  procedure AdoptivEreignisUebernehmen(AEreignis: TGedcomEreignis;
    AVater, AMutter: Integer);
  begin
    Rolle := UpperCase(Trim(AEreignis.AdoptivEltern));
    if Rolle = 'HUSB' then
      AdoptivElternMerken(AVater, 0, AEreignis.Familie)
    else if Rolle = 'WIFE' then
      AdoptivElternMerken(0, AMutter, AEreignis.Familie)
    else if (Rolle = 'BOTH') or (Rolle = '') then
      AdoptivElternMerken(AVater, AMutter, AEreignis.Familie)
    else
    begin
      Inc(Result.Hinweise);
      Result.Protokoll.Hinweis(AEreignis.Knoten,
        'Adoptiveltern-Rolle nicht erkannt.');
    end;
  end;

  procedure FamiliennotizenSchreiben(ANummer: Integer);
  begin
    if (ANummer <= 0) or (F.Notizen.Count = 0) then Exit;
    if DataModule2.PersonPositionieren(ANummer) then
    begin
      FPersonen.Edit;
      NotizenInKommentar(F.Notizen, F.Kennung);
      FPersonen.Post;
    end;
  end;

  procedure FehlendeNotizreferenzenZaehlen(ANotizen: TObjectList);
  var
    N: Integer;
  begin
    for N := 0 to ANotizen.Count - 1 do
      if TGedcomNotiz(ANotizen[N]).ReferenzFehlt then
      begin
        Inc(Result.Hinweise);
        Result.Protokoll.Hinweis(TGedcomNotiz(ANotizen[N]).Knoten,
          'Notizverweis nicht aufloesbar.');
      end;
  end;

  function KindVerweisKnoten(AFamilie: TGedcomFamilie;
    const AKennung: string): TGedcomKnoten;
  var
    N: Integer;
    Knoten: TGedcomKnoten;
  begin
    Result := nil;
    if AFamilie.Knoten = nil then Exit;
    for N := 0 to AFamilie.Knoten.KindAnzahl - 1 do
    begin
      Knoten := AFamilie.Knoten.Kindelemente[N];
      if SameText(Knoten.Tag, 'CHIL') and SameText(Knoten.Wert, AKennung) then
      begin
        Result := Knoten;
        Exit;
      end;
    end;
  end;

  procedure CHILVerweisUebernehmen(AFamilie: TGedcomFamilie;
    const AKennung: string; AVater, AMutter: Integer);
  var
    KindPerson: TGedcomPerson;
    Bezug: TGedcomFamilienbezug;
    Knoten: TGedcomKnoten;
    N, KindNummer, BisherigerVater, BisherigeMutter: Integer;
    Aendern, Widerspruch: Boolean;
  begin
    Knoten := KindVerweisKnoten(AFamilie, AKennung);
    KindPerson := AModell.Person(AKennung);
    if KindPerson = nil then
    begin
      Inc(Result.Hinweise);
      Result.Protokoll.Hinweis(Knoten,
        'Kindverweis nicht aufloesbar; Eltern nicht zugeordnet.');
      Exit;
    end;
    for N := 0 to KindPerson.KinderFamilien.Count - 1 do
    begin
      Bezug := TGedcomFamilienbezug(KindPerson.KinderFamilien[N]);
      if SameText(Bezug.Kennung, AFamilie.Kennung) then Exit;
    end;
    KindNummer := PersonenNummer(Nummern, AKennung);
    if (KindNummer <= 0) or not DataModule2.PersonPositionieren(KindNummer) then
    begin
      Inc(Result.Hinweise);
      Result.Protokoll.Hinweis(Knoten,
        'Kind nicht importiert; Eltern nicht zugeordnet.');
      Exit;
    end;
    BisherigerVater := FPersonen.FieldByName('Vater').AsInteger;
    BisherigeMutter := FPersonen.FieldByName('Mutter').AsInteger;
    Widerspruch :=
      ((AVater > 0) and (BisherigerVater > 0) and
       (AVater <> BisherigerVater)) or
      ((AMutter > 0) and (BisherigeMutter > 0) and
       (AMutter <> BisherigeMutter));
    if Widerspruch then
    begin
      Inc(Result.Hinweise);
      Result.Protokoll.Hinweis(Knoten,
        'CHIL-Verweis widerspricht der Elternzuordnung; bestehende Eltern bleiben erhalten.');
      Exit;
    end;
    Aendern := ((BisherigerVater = 0) and (AVater > 0)) or
      ((BisherigeMutter = 0) and (AMutter > 0));
    if Aendern then
    begin
      FPersonen.Edit;
      if (BisherigerVater = 0) and (AVater > 0) then
        FPersonen.FieldByName('Vater').AsInteger := AVater;
      if (BisherigeMutter = 0) and (AMutter > 0) then
        FPersonen.FieldByName('Mutter').AsInteger := AMutter;
      FPersonen.Post;
    end;
  end;

  procedure SchreibePartnerschaft(ANummer, APartner: Integer;
    AZaehleHinweise: Boolean);
  var
    K: Integer;
    Ereignis: TGedcomEreignis;
    Notizen: TStringList;
  begin
    if (ANummer <= 0) or (APartner <= 0) then Exit;
    Notizen := TStringList.Create;
    try
    FEhen.Append;
    FEhen.FieldByName('Nummer').AsInteger := ANummer;
    FEhen.FieldByName('Epnum').AsInteger := APartner;
    for K := 0 to F.Ereignisse.Count - 1 do
    begin
      Ereignis := TGedcomEreignis(F.Ereignisse[K]);
      Ortsname := OrtUebernehmen(Ereignis, OrtTabelle, Notizen, Notizen, Result,
        AZaehleHinweise, SameText(Ereignis.Tag, 'MARR') or
        SameText(Ereignis.Tag, 'DIV') or SameText(Ereignis.Tag, 'DIVF'),
        SameText(Ereignis.Tag, 'RESI'));
      if Ereignis.Religion <> '' then
        Notizen.Add('GEDCOM ' + Ereignis.Tag + ' RELI ' + Ereignis.Religion);
      if SameText(Ereignis.Tag, 'ENGA') then
      begin
        if FEhen.FieldByName('Verbind').AsString = '' then
          FEhen.FieldByName('Verbind').AsString := EheVerbindungVerlobung;
        if Ereignis.Datum <> '' then Notizen.Add(DatumsNotiz(Ereignis));
      end;
      if SameText(Ereignis.Tag, 'MARR') then
      begin
        if DatumAufteilen(Ereignis, Tag, Monat, Jahr) then
        begin
          Notizen.Add(DatumsNotiz(Ereignis));
          if AZaehleHinweise then
          begin
            Inc(Result.Hinweise);
            Inc(Result.DatumsHinweise);
            if Ereignis.Knoten <> nil then
              Result.Protokoll.Hinweis(Ereignis.Knoten.Kind('DATE'),
                'Heiratsdatum nur teilweise oder nicht im Datumsfeld; siehe Kommentar.');
          end;
        end;
        FEhen.FieldByName('Verbind').AsString := EheVerbindungEheschliessung;
        if SameText(Ereignis.Typ, 'CIVIL') then
        begin
          FEhen.FieldByName('Satag').AsString := Tag;
          FEhen.FieldByName('Samonat').AsString := Monat;
          FEhen.FieldByName('Sajahr').AsString := Jahr;
          if Ortsname <> '' then FEhen.FieldByName('Saort').AsString := Ortsname;
        end
        else
        begin
          FEhen.FieldByName('Htag').AsString := Tag;
          FEhen.FieldByName('Hmonat').AsString := Monat;
          FEhen.FieldByName('Hjahr').AsString := Jahr;
          if Ortsname <> '' then FEhen.FieldByName('Hort').AsString := Ortsname;
        end;
      end
      else if SameText(Ereignis.Tag, 'DIV') or SameText(Ereignis.Tag, 'DIVF') then
      begin
        if DatumAufteilen(Ereignis, Tag, Monat, Jahr) then
        begin
          Notizen.Add(DatumsNotiz(Ereignis));
          if AZaehleHinweise then
          begin
            Inc(Result.Hinweise);
            Inc(Result.DatumsHinweise);
            if Ereignis.Knoten <> nil then
              Result.Protokoll.Hinweis(Ereignis.Knoten.Kind('DATE'),
                'Scheidungsdatum nur teilweise oder nicht im Datumsfeld; siehe Kommentar.');
          end;
        end;
        FEhen.FieldByName('Schtag').AsString := Tag;
        FEhen.FieldByName('Schmonat').AsString := Monat;
        FEhen.FieldByName('Schjahr').AsString := Jahr;
        if Ortsname <> '' then FEhen.FieldByName('Schort').AsString := Ortsname;
      end;
    end;
    QuellenUebernehmen(F.Quellen, True, QuellTabelle, Notizen, Notizen, Result,
      AZaehleHinweise, False);
    FEhen.Post;
    if (Notizen.Count > 0) and DataModule2.PersonPositionieren(ANummer) then
    begin
      FPersonen.Edit;
      for K := 0 to Notizen.Count - 1 do
        VirtuellenKommentarErgaenzen('Familie: ' + Notizen[K]);
      FPersonen.Post;
    end;
    finally
      Notizen.Free;
    end;
  end;

  procedure FamilienmetadatenOhnePartnerschaft(ANummer: Integer;
    AZaehleHinweise: Boolean);
  var
    K: Integer;
    E: TGedcomEreignis;
    Texte: TStringList;
  begin
    Texte := TStringList.Create;
    try
      for K := 0 to F.Ereignisse.Count - 1 do
      begin
        E := TGedcomEreignis(F.Ereignisse[K]);
        OrtUebernehmen(E, OrtTabelle, Texte, Texte, Result, AZaehleHinweise,
          False, SameText(E.Tag, 'RESI'));
        if E.Religion <> '' then
          Texte.Add('GEDCOM ' + E.Tag + ' RELI ' + E.Religion);
        if SameText(E.Tag, 'ENGA') and (E.Datum <> '') then
          Texte.Add(DatumsNotiz(E));
      end;
      QuellenUebernehmen(F.Quellen, True, QuellTabelle, Texte, Texte, Result,
        AZaehleHinweise, True);
      if (ANummer > 0) and (Texte.Count > 0) and
        DataModule2.PersonPositionieren(ANummer) then
      begin
        FPersonen.Edit;
        for K := 0 to Texte.Count - 1 do
          VirtuellenKommentarErgaenzen('Familie: ' + Texte[K]);
        FPersonen.Post;
      end
      else if (ANummer = 0) and AZaehleHinweise then
        Inc(Result.Hinweise, Texte.Count);
    finally
      Texte.Free;
    end;
  end;

  procedure FamilienWohnorteUebernehmen;
  var
    PersonIndex, FamilienIndex, EreignisIndex, FaktIndex, Nummer, N: Integer;
    Person: TGedcomPerson;
    Familie: TGedcomFamilie;
    E: TGedcomEreignis;
    Fakt: TGedcomFakt;
    Zeilen: TStringList;
    Text, Abschnitt: string;
    function PersonHatAdresse(const AAdresse: string): Boolean;
    var T: Integer;
    begin
      Result := True;
      for T := 0 to Person.Fakten.Count - 1 do
        if SameText(TGedcomFakt(Person.Fakten[T]).Tag, 'ADDR') and
          SameText(Trim(TGedcomFakt(Person.Fakten[T]).Wert), Trim(AAdresse)) then
          Exit;
      for T := 0 to Person.Ereignisse.Count - 1 do
        if SameText(TGedcomEreignis(Person.Ereignisse[T]).Tag, 'RESI') and
          SameText(Trim(TGedcomEreignis(Person.Ereignisse[T]).Adresse),
            Trim(AAdresse)) then Exit;
      Result := False;
    end;
  begin
    Zeilen := TStringList.Create;
    try
      for PersonIndex := 0 to AModell.Personen.Count - 1 do
      begin
        Person := TGedcomPerson(AModell.Personen[PersonIndex]);
        if Person.Kennung = '' then Continue;
        Zeilen.Clear;
        for FamilienIndex := 0 to AModell.Familien.Count - 1 do
        begin
          Familie := TGedcomFamilie(AModell.Familien[FamilienIndex]);
          if not SameText(Familie.Mann, Person.Kennung) and
            not SameText(Familie.Frau, Person.Kennung) then Continue;
          for EreignisIndex := 0 to Familie.Ereignisse.Count - 1 do
          begin
            E := TGedcomEreignis(Familie.Ereignisse[EreignisIndex]);
            if not SameText(E.Tag, 'RESI') then Continue;
            Text := FamilienWohnortText(E, Familie.Quellen);
            if (Text <> '') and (Zeilen.IndexOf(Text) < 0) then Zeilen.Add(Text);
          end;
          for FaktIndex := 0 to Familie.Fakten.Count - 1 do
          begin
            Fakt := TGedcomFakt(Familie.Fakten[FaktIndex]);
            if not SameText(Fakt.Tag, 'ADDR') or (Trim(Fakt.Wert) = '') then Continue;
            if PersonHatAdresse(Fakt.Wert) then Continue;
            Text := 'Adresse: ' + Fakt.Wert;
            if Zeilen.IndexOf(Text) < 0 then Zeilen.Add(Text);
          end;
        end;
        if Zeilen.Count = 0 then Continue;
        Nummer := PersonenNummer(Nummern, Person.Kennung);
        if (Nummer <= 0) or not DataModule2.PersonPositionieren(Nummer) then Continue;
        Abschnitt := 'Wohnort (Familie):';
        for N := 0 to Zeilen.Count - 1 do
          Abschnitt := Abschnitt + #13#10 + Zeilen[N];
        FPersonen.Edit;
        KommentarErgaenzen(Abschnitt);
        FPersonen.Post;
      end;
    finally
      Zeilen.Free;
    end;
  end;

begin
  SicherstellenDaten;
  if GetACP = 65001 then
    raise Exception.Create('Die BDE-Zeichenkodierung ist bei aktivem UTF-8 ' +
      'als Windows-Systemcodepage nicht ausreichend geprueft. Es wurden keine Daten importiert.');
  if HatAnsiZeichenverlust(ADokument.Wurzel) and not AErlaubeBDEZeichenverlust then
    raise EBDEZeichenverlust.Create(
      'Die GEDCOM-Datei enthaelt Zeichen ausserhalb der lokalen ANSI-Zeichenkodierung. ' +
      'Es wurden keine Daten importiert.');
  DataModule2.PruefeGedcomImportVorbedingungen;
  BDEVerlust := DataModule2.PruefeGedcomBdeZeichenkodierung(AModell);
  Result := TGedcomImportErgebnis.Create;
  try
  Result.Protokoll.PruefeDokument(ADokument);
  if BDEVerlust then
    Result.Protokoll.ZeichenverlustPruefen(ADokument);
  Result.Meldung := '';
  Nummern := TStringList.Create;
  Notizen := TStringList.Create;
  WeitereNotizen := TStringList.Create;
  QuellTabelle := nil;
  OrtTabelle := nil;
  Zurueckgerollt := False;
  try
    DataModule2.BeginnePersonenLadevorgang;
    try
      DataModule2.GedcomImportTabellenOeffnen;
      QuellTabelle := DataModule2.GedcomImportQuellTabelle;
      OrtTabelle := DataModule2.GedcomImportOrtTabelle;
      try
        DataModule2.GedcomImportTransaktionBeginnen;
        try
          try
      Hoechste := 0;
      DataModule2.PersonenIndexZuruecksetzen;
      FPersonen.First;
      while not FPersonen.Eof do
      begin
        if FPersonen.FieldByName('Nummer').AsInteger > Hoechste then
          Hoechste := FPersonen.FieldByName('Nummer').AsInteger;
        FPersonen.Next;
      end;

      for I := 0 to AModell.Personen.Count - 1 do
      begin
        P := TGedcomPerson(AModell.Personen[I]);
        Inc(Hoechste);
        Nummern.Add(P.Kennung + '=' + IntToStr(Hoechste));
        FPersonen.Append;
        FPersonen.FieldByName('Nummer').AsInteger := Hoechste;
        FPersonen.FieldByName('Name').AsString := P.Name;
        FPersonen.FieldByName('Vornamen').AsString := P.Vornamen;
        FPersonen.FieldByName('Geschlecht').AsString := LowerCase(
          Copy(P.Geschlecht, 1, 1));
        if SameText(P.Geschlecht, 'F') then
          FPersonen.FieldByName('Geschlecht').AsString := 'w'
        else if SameText(P.Geschlecht, 'U') then
          FPersonen.FieldByName('Geschlecht').AsString := 'x';
        NamenUebernehmen(P, Result);
        NotizenInKommentar(P.Notizen, '');
        TextfaktenInFeld(P.Rufnamen, FPersonen.FieldByName('Rufname'),
          'Rufname', Result);
        TextfaktenInFeld(P.Spitznamen, FPersonen.FieldByName('Namex'),
          'Spitzname', Result);
        Notizen.Clear;
        WeitereNotizen.Clear;
        for J := 0 to P.Ereignisse.Count - 1 do
        begin
          Ereignis := TGedcomEreignis(P.Ereignisse[J]);
          Ortsname := OrtUebernehmen(Ereignis, OrtTabelle, Notizen, WeitereNotizen,
            Result, True,
            EreignisHatOrtsfeld(Ereignis.Tag), True);
          EreignisInPersonSchreiben(Ereignis, P.Kennung, Ortsname, Result);
        end;
        QuellenUebernehmen(P.Quellen, False, QuellTabelle, Notizen, WeitereNotizen,
          Result, True, False);
        EreignisnotizenInKommentar(P.Ereignisse, P.Quellen);
        PersonenAdressenInKommentar(P.Fakten);
        for J := 0 to Notizen.Count - 1 do KommentarErgaenzen(Notizen[J]);
        for J := 0 to WeitereNotizen.Count - 1 do
          VirtuellenKommentarErgaenzen(WeitereNotizen[J]);
        for J := 0 to P.Fakten.Count - 1 do
          FaktInPersonSchreiben(TGedcomFakt(P.Fakten[J]), Result);
        FehlendeNotizreferenzenZaehlen(P.Notizen);
        FPersonen.FieldByName('Lebt').AsString := 'n';
        FPersonen.Post;
        Inc(Result.Personen);
      end;

      for I := 0 to AModell.Familien.Count - 1 do
      begin
        F := TGedcomFamilie(AModell.Familien[I]);
        Mann := PersonenNummer(Nummern, F.Mann);
        Frau := PersonenNummer(Nummern, F.Frau);
        if (Mann > 0) and (Frau > 0) then
        begin
          SchreibePartnerschaft(Mann, Frau, True);
          SchreibePartnerschaft(Frau, Mann, False);
        end
        else if Mann > 0 then FamilienmetadatenOhnePartnerschaft(Mann, True)
        else FamilienmetadatenOhnePartnerschaft(Frau, True);
        FamiliennotizenSchreiben(Mann);
        if Frau <> Mann then FamiliennotizenSchreiben(Frau);
        FehlendeNotizreferenzenZaehlen(F.Notizen);
        if (Mann = 0) and (Frau = 0) then
        begin
          Result.Protokoll.Hinweis(F.Knoten,
            'Keine Partner aufloesbar; Familienangaben nicht vollstaendig zugeordnet.');
          Inc(Result.Hinweise, F.Notizen.Count);
          for J := 0 to F.Ereignisse.Count - 1 do
          begin
            Ereignis := TGedcomEreignis(F.Ereignisse[J]);
            if SameText(Ereignis.Tag, 'RESI') and
              (FamilienWohnortText(Ereignis, F.Quellen) <> '') then
              Inc(Result.Hinweise);
          end;
          for J := 0 to F.Fakten.Count - 1 do
            if SameText(TGedcomFakt(F.Fakten[J]).Tag, 'ADDR') and
              (Trim(TGedcomFakt(F.Fakten[J]).Wert) <> '') then
              Inc(Result.Hinweise);
        end;
        Inc(Result.Familien);
      end;

      FamilienWohnorteUebernehmen;

      for I := 0 to AModell.Personen.Count - 1 do
      begin
        P := TGedcomPerson(AModell.Personen[I]);
        Kind := PersonenNummer(Nummern, P.Kennung);
        AdoptivVater := 0;
        AdoptivMutter := 0;
        for J := 0 to P.KinderFamilien.Count - 1 do
        begin
          B := TGedcomFamilienbezug(P.KinderFamilien[J]);
          F := AModell.Familie(B.Kennung);
          if F = nil then
          begin
            Result.Protokoll.Hinweis(B.Knoten, 'Familienverweis nicht aufloesbar.');
            Continue;
          end;
          Mann := PersonenNummer(Nummern, F.Mann);
          Frau := PersonenNummer(Nummern, F.Frau);
          Adoption := SameText(B.Beziehung, 'adopted') or
            SameText(B.Beziehung, 'adoption');
          if Adoption then
          begin
            HatAdoptivEreignis := False;
            for K := 0 to P.Ereignisse.Count - 1 do
            begin
              Ereignis := TGedcomEreignis(P.Ereignisse[K]);
              if SameText(Ereignis.Tag, 'ADOP') and
                SameText(Ereignis.Familie, B.Kennung) then
              begin
                HatAdoptivEreignis := True;
                AdoptivEreignisUebernehmen(Ereignis, Mann, Frau);
              end;
            end;
            if not HatAdoptivEreignis then
              AdoptivElternMerken(Mann, Frau, B.Kennung);
          end
          else if (Mann > 0) or (Frau > 0) then
          begin
            if DataModule2.PersonPositionieren(Kind) then
            begin
              FPersonen.Edit;
              FPersonen.FieldByName('Vater').AsInteger := Mann;
              FPersonen.FieldByName('Mutter').AsInteger := Frau;
              FPersonen.Post;
            end;
          end;
        end;
        for J := 0 to P.Ereignisse.Count - 1 do
        begin
          Ereignis := TGedcomEreignis(P.Ereignisse[J]);
          if not SameText(Ereignis.Tag, 'ADOP') or (Ereignis.Familie = '') then
            Continue;
          HatAdoptivEreignis := False;
          for K := 0 to P.KinderFamilien.Count - 1 do
          begin
            B := TGedcomFamilienbezug(P.KinderFamilien[K]);
            if SameText(B.Kennung, Ereignis.Familie) and
              (SameText(B.Beziehung, 'adopted') or SameText(B.Beziehung, 'adoption')) then
              HatAdoptivEreignis := True;
          end;
          if HatAdoptivEreignis then Continue;
          F := AModell.Familie(Ereignis.Familie);
          if F = nil then
          begin
            Inc(Result.Hinweise);
            Result.Protokoll.Hinweis(Ereignis.Knoten, 'Adoptivfamilie nicht aufloesbar.');
          end
          else
            AdoptivEreignisUebernehmen(Ereignis,
              PersonenNummer(Nummern, F.Mann), PersonenNummer(Nummern, F.Frau));
        end;
        if (AdoptivVater > 0) or (AdoptivMutter > 0) then
        begin
          if AdoptionVorhanden(Kind) then
          begin
            Inc(Result.Hinweise);
            Result.Protokoll.Hinweis(P.Knoten, 'Weitere Adoption nicht als Datensatz uebernommen.');
          end
          else
          begin
            FAdoptionen.Append;
            FAdoptionen.FieldByName('Nummer').AsInteger := Kind;
            FAdoptionen.FieldByName('Av').AsInteger := AdoptivVater;
            FAdoptionen.FieldByName('Am').AsInteger := AdoptivMutter;
            FAdoptionen.Post;
            if DataModule2.PersonPositionieren(Kind) then
            begin
              FPersonen.Edit;
              if AdoptivVater > 0 then FPersonen.FieldByName('Kistat').AsString := 'V';
              if AdoptivMutter > 0 then
                FPersonen.FieldByName('Kistat').AsString :=
                  FPersonen.FieldByName('Kistat').AsString + 'M';
              FPersonen.Post;
            end;
            Inc(Result.Adoptionen);
          end;
        end;
      end;

      for I := 0 to AModell.Familien.Count - 1 do
      begin
        F := TGedcomFamilie(AModell.Familien[I]);
        Mann := PersonenNummer(Nummern, F.Mann);
        Frau := PersonenNummer(Nummern, F.Frau);
        for J := 0 to F.Kinder.Count - 1 do
          CHILVerweisUebernehmen(F, F.Kinder[J], Mann, Frau);
      end;
            DataModule2.GedcomImportCommit;
          except
            on E: Exception do
            begin
              Abbruchfehler := DataModule2.GedcomImportAenderungenVerwerfen;
              try
                if DataModule2.GedcomImportRollback then
                  Zurueckgerollt := True;
              except
                on R: Exception do
                  raise Exception.Create(E.Message + #13#10 +
                    IEGedcomRollbackFehler + R.Message + Abbruchfehler);
              end;
              if Abbruchfehler <> '' then
                E.Message := E.Message + #13#10 +
                  IEGedcomVerwerfenFehler + Abbruchfehler;
              raise;
            end;
          end;
        finally
          DataModule2.GedcomImportTransaktionSchliessen;
        end;
      finally
        DataModule2.GedcomImportZustandWiederherstellen(Zurueckgerollt);
      end;
      Result.Meldung := Format(
        '%d Personen, %d Familien und %d Adoptionen eingelesen.' +
        #13#10 + '%d weitere Eintr' + #228 +
        'ge sind noch nicht auf Tabellenfelder abgebildet.',
        [Result.Personen, Result.Familien, Result.Adoptionen, Result.Hinweise]);
      if Result.DatumsHinweise > 0 then
        Result.Meldung := Result.Meldung + #13#10 + Format(
          '%d Datumsangaben sind nur teilweise oder nicht abgebildet; ' +
          'die GEDCOM-Originalwerte stehen im Personenkommentar.',
          [Result.DatumsHinweise]);
      if AErlaubeBDEZeichenverlust then
        Result.Meldung := Result.Meldung + #13#10 +
          'Achtung: Der Import mit nicht darstellbaren ANSI-Zeichen wurde bestaetigt.';
    finally
      try
        DataModule2.BeendePersonenLadevorgang;
      finally
        DataModule2.GedcomImportKopienFreigeben;
      end;
    end;
  finally
    WeitereNotizen.Free;
    Notizen.Free;
    Nummern.Free;
  end;
  except
    Result.Free;
    raise;
  end;
end;

end.
