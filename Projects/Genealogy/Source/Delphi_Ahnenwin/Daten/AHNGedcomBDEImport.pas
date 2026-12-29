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

uses Windows, DB, DBTables, Variants, StrUtils, AHNDatenmodul, AHNHelpers,
  AHNVirtuelleFelder, AHNCodeCombo, AHNEheDaten, BDE, AHNImportExportUIStrings,
  AHNGedcomModellStrings;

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
  if AText = '' then Exit;
  TrenneKommentar(DataModule2.tblPersonenKommentar.AsString, Virtuell, Sichtbar);
  if Sichtbar <> '' then Sichtbar := Sichtbar + #13#10#13#10;
  DataModule2.tblPersonenKommentar.AsString :=
    KommentarMitText(DataModule2.tblPersonenKommentar.AsString, Sichtbar + AText);
end;

procedure VirtuellenKommentarErgaenzen(const AText: string);
begin
  DataModule2.tblPersonenKommentar.AsString :=
    KommentarVirtuellErgaenzen(DataModule2.tblPersonenKommentar.AsString, AText);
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
    if (DataModule2.tblPersonenIDNR.AsString = '') and (Trim(AFakt.Wert) <> '') then
      DataModule2.tblPersonenIDNR.AsString :=
        Copy(AFakt.Wert, 1, DataModule2.tblPersonenIDNR.Size)
    else
    begin
      KommentarErgaenzen(FaktNotiz(AFakt));
      Inc(AErgebnis.Hinweise);
      AErgebnis.Protokoll.Hinweis(AFakt.Knoten, 'Feld bereits belegt oder Wert leer; siehe Personenkommentar.');
      Exit;
    end;
    if (Length(AFakt.Wert) > DataModule2.tblPersonenIDNR.Size) or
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
    if (DataModule2.tblPersonenHausname.AsString = '') and (Trim(Besitz) <> '') then
    begin
      DataModule2.tblPersonenHausname.AsString :=
        Copy(Besitz, 1, DataModule2.tblPersonenHausname.Size);
      if (Length(Besitz) > DataModule2.tblPersonenHausname.Size) or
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
    if (Kuerzel <> '') and (DataModule2.tblPersonenReligion.AsString = '') then
      DataModule2.tblPersonenReligion.AsString := Kuerzel
    else if (Kuerzel = '') or
      not SameText(DataModule2.tblPersonenReligion.AsString, Kuerzel) then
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
  Result := False;
  DataModule2.tblAdoptionen.First;
  while not DataModule2.tblAdoptionen.Eof do
  begin
    if DataModule2.tblAdoptionenNummer.AsInteger = ANummer then
    begin
      Result := True;
      Exit;
    end;
    DataModule2.tblAdoptionen.Next;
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
    DatumWennLeer(DataModule2.tblPersonenGebtag,
      DataModule2.tblPersonenGebmonat, DataModule2.tblPersonenGebjahr);
    OrtWennLeer(DataModule2.tblPersonenGebort);
  end
  else if (AE.Tag = 'BAPM') or (AE.Tag = 'BAP') or (AE.Tag = 'CHR') then
  begin
    DatumWennLeer(DataModule2.tblPersonenTauftag,
      DataModule2.tblPersonenTaufmonat, DataModule2.tblPersonenTaufjahr);
    OrtWennLeer(DataModule2.tblPersonenTaufort);
  end
  else if SameText(AE.Tag, 'DEAT') then
  begin
    DatumWennLeer(DataModule2.tblPersonenSttag,
      DataModule2.tblPersonenStmonat, DataModule2.tblPersonenStjahr);
    OrtWennLeer(DataModule2.tblPersonenStort);
    TextfaktenInFeld(AE.Todesursachen, DataModule2.tblPersonenTodesurs,
      'Todesursache', AErgebnis);
  end
  else if (AE.Tag = 'BURI') or (AE.Tag = 'CREM') then
  begin
    DatumWennLeer(DataModule2.tblPersonenBegtag,
      DataModule2.tblPersonenBegmonat, DataModule2.tblPersonenBegjahr);
    OrtWennLeer(DataModule2.tblPersonenBegort);
  end
  else if AE.Tag = 'RESI' then
  begin
    OrtWennLeer(DataModule2.tblPersonenLebensort);
  end
  else if AE.Tag = 'OCCU' then
  begin
    if DataModule2.tblPersonenBeruf.AsString = '' then
      DataModule2.tblPersonenBeruf.AsString := AE.Beschreibung;
  end;
end;

function KopieTabelle(AOriginal: TTable; const AIndex: string): TTable;
begin
  Result := TTable.Create(nil);
  try
    Result.SessionName := AOriginal.SessionName;
    Result.DatabaseName := AOriginal.DatabaseName;
    Result.TableName := AOriginal.TableName;
    Result.IndexName := AIndex;
    Result.Open;
  except
    Result.Free;
    raise;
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

function PruefeBDEZeichenkodierung(AModell: TGedcomModell): Boolean;
var
  PersonenTabelle, EhenTabelle, QuellenTabelle, OrteTabelle: TTable;
  I, J: Integer;
  P: TGedcomPerson;
  F: TGedcomFamilie;

  function Lesetabelle(AOriginal: TTable): TTable;
  begin
    Result := TTable.Create(nil);
    try
      Result.SessionName := AOriginal.SessionName;
      Result.DatabaseName := AOriginal.DatabaseName;
      Result.TableName := AOriginal.TableName;
      Result.ReadOnly := True;
      Result.Open;
      if Result.Locale = nil then
        raise Exception.Create('BDE-Sprachtreiber nicht verfuegbar. ' +
          'Es wurden keine Daten importiert.');
    except
      Result.Free;
      raise;
    end;
  end;

  procedure PruefeText(ATabelle: TTable; const AText: string);
  var
    AnsiText, NativeText, RueckText: AnsiString;
    Verlust: LongBool;
    Status: DBIResult;
  begin
    if AText = '' then Exit;
    AnsiText := AnsiString(AText);
    SetLength(NativeText, Length(AnsiText));
    SetLength(RueckText, Length(AnsiText));
    Verlust := False;
    Status := DbiAnsiToNative(ATabelle.Locale, PAnsiChar(NativeText),
      PAnsiChar(AnsiText), Length(AnsiText), Verlust);
    if (Status = 0) and not Verlust then
      Status := DbiNativeToAnsi(ATabelle.Locale, PAnsiChar(RueckText),
        PAnsiChar(NativeText), Length(NativeText), Verlust);
    if Status <> 0 then
      raise Exception.Create('BDE-Zeichenpruefung fehlgeschlagen. ' +
        'Es wurden keine Daten importiert.');
    if Verlust or (AnsiText <> RueckText) then Result := True;
  end;

  procedure PruefeListe(AListe: TStrings);
  var N: Integer;
  begin
    for N := 0 to AListe.Count - 1 do PruefeText(PersonenTabelle, AListe[N]);
  end;

  procedure PruefeNotizen(AListe: TObjectList);
  var N: Integer; Notiz: TGedcomNotiz;
  begin
    for N := 0 to AListe.Count - 1 do
    begin
      Notiz := TGedcomNotiz(AListe[N]);
      PruefeText(PersonenTabelle, Notiz.Kontext);
      PruefeText(PersonenTabelle, Notiz.Text);
    end;
  end;

  procedure PruefeFakten(AListe: TObjectList);
  var N: Integer; Fakt: TGedcomFakt;
  begin
    for N := 0 to AListe.Count - 1 do
    begin
      Fakt := TGedcomFakt(AListe[N]);
      PruefeText(PersonenTabelle, Fakt.Tag);
      PruefeText(PersonenTabelle, Fakt.Wert);
      PruefeText(PersonenTabelle, Fakt.Unterstruktur);
      PruefeText(PersonenTabelle, Fakt.AenderungsDatum);
      PruefeText(PersonenTabelle, Fakt.AenderungsZeit);
    end;
  end;

  procedure PruefeQuellen(AListe: TObjectList; AFamilie: Boolean);
  var N: Integer; Quelle: TGedcomQuelle;
  begin
    for N := 0 to AListe.Count - 1 do
    begin
      Quelle := TGedcomQuelle(AListe[N]);
      PruefeText(PersonenTabelle, Quelle.Kontext);
      PruefeText(PersonenTabelle, Quelle.Titel);
      PruefeText(PersonenTabelle, Quelle.Seite);
      if Length(Trim(Quelle.Titel)) <= QuellenTabelle.FieldByName('Titel').Size then
        PruefeText(QuellenTabelle, Trim(Quelle.Titel));
      if AFamilie and ((Quelle.Kontext = 'MARR') or
        (Quelle.Kontext = 'DIV') or (Quelle.Kontext = 'DIVF')) then
        PruefeText(EhenTabelle, Trim(Quelle.Titel));
    end;
  end;

  procedure PruefeEreignisse(AListe: TObjectList; AFamilie: Boolean);
  var N, J: Integer; Ereignis: TGedcomEreignis; Ort: TGedcomOrt;
    Ortsname: TGedcomOrtsname;
  begin
    for N := 0 to AListe.Count - 1 do
    begin
      Ereignis := TGedcomEreignis(AListe[N]);
      PruefeText(PersonenTabelle, Ereignis.Tag);
      PruefeText(PersonenTabelle, Ereignis.Typ);
      PruefeText(PersonenTabelle, Ereignis.Datum);
      PruefeText(PersonenTabelle, Ereignis.Ort);
      PruefeText(PersonenTabelle, Ereignis.Beschreibung);
      PruefeText(PersonenTabelle, Ereignis.Religion);
      PruefeText(PersonenTabelle, Ereignis.Adresse);
      PruefeFakten(Ereignis.Todesursachen);
      PruefeNotizen(Ereignis.Notizen);
      Ort := Ereignis.Ortsdaten;
      if Ort <> nil then
      begin
        PruefeText(PersonenTabelle, Ort.Original);
        PruefeText(PersonenTabelle, Ort.Name);
        PruefeText(OrteTabelle, Ort.Name);
        PruefeText(OrteTabelle, Ort.PLZ);
        PruefeText(OrteTabelle, Ort.Gov);
        PruefeText(OrteTabelle, Ort.Breite);
        PruefeText(OrteTabelle, Ort.Laenge);
        PruefeText(OrteTabelle, Ort.Maid);
        PruefeText(OrteTabelle, Ort.Kreis);
        PruefeText(OrteTabelle, Ort.Bundesland);
        PruefeText(OrteTabelle, Ort.Staat);
        PruefeText(OrteTabelle, Ort.Regierungsbezirk);
        for J := 0 to Ort.Ortsnamen.Count - 1 do
        begin
          Ortsname := TGedcomOrtsname(Ort.Ortsnamen[J]);
          PruefeText(PersonenTabelle, Ortsname.Wert);
          PruefeText(PersonenTabelle, Ortsname.Sprache);
          PruefeText(PersonenTabelle, Ortsname.Typ);
        end;
        if AFamilie and (SameText(Ereignis.Tag, 'MARR') or
          SameText(Ereignis.Tag, 'DIV') or SameText(Ereignis.Tag, 'DIVF')) then
          PruefeText(EhenTabelle, Ort.Name);
      end;
    end;
  end;

begin
  Result := False;
  PersonenTabelle := nil;
  EhenTabelle := nil;
  QuellenTabelle := nil;
  OrteTabelle := nil;
  try
    PersonenTabelle := Lesetabelle(DataModule2.tblPersonen);
    EhenTabelle := Lesetabelle(DataModule2.tblEhen);
    QuellenTabelle := Lesetabelle(DataModule2.tblGedcomQuellenTitel);
    OrteTabelle := Lesetabelle(DataModule2.tblOrte);
    for I := 0 to AModell.Personen.Count - 1 do
    begin
      P := TGedcomPerson(AModell.Personen[I]);
      PruefeText(PersonenTabelle, P.Name);
      PruefeText(PersonenTabelle, P.Vornamen);
      PruefeText(PersonenTabelle, P.Geschlecht);
      PruefeListe(P.AlternativeNamen);
      PruefeFakten(P.Rufnamen);
      PruefeFakten(P.Spitznamen);
      PruefeNotizen(P.Notizen);
      PruefeFakten(P.Fakten);
      PruefeQuellen(P.Quellen, False);
      PruefeEreignisse(P.Ereignisse, False);
    end;
    for I := 0 to AModell.Familien.Count - 1 do
    begin
      F := TGedcomFamilie(AModell.Familien[I]);
      PruefeNotizen(F.Notizen);
      for J := 0 to F.Fakten.Count - 1 do
        if SameText(TGedcomFakt(F.Fakten[J]).Tag, 'ADDR') then
          PruefeText(PersonenTabelle, TGedcomFakt(F.Fakten[J]).Wert);
      PruefeQuellen(F.Quellen, True);
      PruefeEreignisse(F.Ereignisse, True);
    end;
  finally
    OrteTabelle.Free;
    QuellenTabelle.Free;
    EhenTabelle.Free;
    PersonenTabelle.Free;
  end;
end;

procedure NamenUebernehmen(APerson: TGedcomPerson;
  AErgebnis: TGedcomImportErgebnis);
var
  I: Integer;
  Wert, Neu: string;
begin
  for I := 0 to APerson.AlternativeNamen.Count - 1 do
  begin
    Wert := APerson.AlternativeNamen[I];
    if SameText(Wert, Trim(APerson.Vornamen + ' ' + APerson.Name)) then Continue;
    Neu := DataModule2.tblPersonenNamex.AsString;
    if Neu <> '' then Neu := Neu + '; ';
    Neu := Neu + Wert;
    if Length(Neu) <= DataModule2.tblPersonenNamex.Size then
      DataModule2.tblPersonenNamex.AsString := Neu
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
end;

procedure QuelleAnlegen(ATabelle: TTable; const ATitel: string);
begin
  if (ATitel = '') or (Length(ATitel) > ATabelle.FieldByName('Titel').Size) then
    Exit;
  if not ATabelle.FindKey([ATitel]) then
  begin
    ATabelle.Append;
    ATabelle.FieldByName('Titel').AsString := ATitel;
    ATabelle.Post;
  end;
end;

procedure QuellenUebernehmen(AQuellen: TObjectList; AFamilie: Boolean;
  ATabelle: TTable; ANotizen, AWeitereNotizen: TStrings; AErgebnis: TGedcomImportErgebnis;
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
        if SameText(Q.Typ, 'CIVIL') then Feld := DataModule2.tblEhenSaqu
        else Feld := DataModule2.tblEhenHqu;
      end
      else if (Q.Kontext = 'DIV') or (Q.Kontext = 'DIVF') then
        Feld := DataModule2.tblEhenSchqu;
    end
    else if (Q.Kontext = '') or (Q.Kontext = 'NAME') then
      Feld := DataModule2.tblPersonenQuelle
    else if Q.Kontext = 'BIRT' then Feld := DataModule2.tblPersonenQuelleg
    else if (Q.Kontext = 'BAPM') or (Q.Kontext = 'BAP') or (Q.Kontext = 'CHR') then
      Feld := DataModule2.tblPersonenQuellet
    else if Q.Kontext = 'DEAT' then Feld := DataModule2.tblPersonenQuelles
    else if (Q.Kontext = 'BURI') or (Q.Kontext = 'CREM') then
      Feld := DataModule2.tblPersonenQuelleb;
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

function OrtUebernehmen(AE: TGedcomEreignis; ATabelle: TTable;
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
  else if ATabelle.FindKey([O.Name]) then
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
  QuellTabelle, OrtTabelle: TTable;
  Notizen, WeitereNotizen: TStringList;
  AlterEhenIndex, AlterPersonenIndex, AltePersonenIndexfelder: string;
  AlterEhenMaster: TDataSource;
  Datenbank: TDatabase;
  AlteIsolation: TTransIsolation;
  Zurueckgerollt, EhenWiederhergestellt: Boolean;
  Abbruchfehler: string;

  procedure VerwerfeTabellenaenderung(ATabelle: TTable);
  begin
    try
      if (ATabelle <> nil) and (ATabelle.State in [dsEdit, dsInsert]) then
        ATabelle.Cancel;
    except
      on E: Exception do
        Abbruchfehler := Abbruchfehler + #13#10 + ATabelle.TableName +
          ': ' + E.Message;
    end;
  end;

  procedure PruefeImportTabellen;
  var
    N: Integer;
    Tabelle: TDBDataSet;
    procedure PruefeDatenbank(ATabelle: TTable);
    begin
      if (CompareText(ATabelle.DatabaseName,
          DataModule2.tblPersonen.DatabaseName) <> 0) or
        (CompareText(ATabelle.SessionName,
          DataModule2.tblPersonen.SessionName) <> 0) then
        raise Exception.Create(IEGedcomDatenbankenVerschieden);
    end;
  begin
    PruefeDatenbank(DataModule2.tblEhen);
    PruefeDatenbank(DataModule2.tblAdoptionen);
    PruefeDatenbank(DataModule2.tblGedcomQuellenTitel);
    PruefeDatenbank(DataModule2.tblOrte);
    for N := 0 to DataModule2.ComponentCount - 1 do
      if DataModule2.Components[N] is TDBDataSet then
      begin
        Tabelle := TDBDataSet(DataModule2.Components[N]);
        if Tabelle.Active and (Tabelle.State in [dsEdit, dsInsert]) and
          (CompareText(Tabelle.DatabaseName,
            DataModule2.tblPersonen.DatabaseName) = 0) and
          (CompareText(Tabelle.SessionName,
            DataModule2.tblPersonen.SessionName) = 0) then
          raise Exception.Create(IEGedcomOffeneAenderungen + ' (' +
            Tabelle.Name + ')');
      end;
  end;

  procedure AdoptivElternMerken(AVater, AMutter: Integer; const AKennung: string);
  begin
    if ((AVater > 0) and (AdoptivVater > 0) and (AdoptivVater <> AVater)) or
      ((AMutter > 0) and (AdoptivMutter > 0) and (AdoptivMutter <> AMutter)) then
    begin
      if DataModule2.tblPersonen.FindKey([Kind]) then
      begin
        DataModule2.tblPersonen.Edit;
        KommentarErgaenzen('GEDCOM Adoption: weitere Adoptiveltern ' +
          IntToStr(AVater) + '/' + IntToStr(AMutter));
        DataModule2.tblPersonen.Post;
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
    if DataModule2.tblPersonen.FindKey([ANummer]) then
    begin
      DataModule2.tblPersonen.Edit;
      NotizenInKommentar(F.Notizen, F.Kennung);
      DataModule2.tblPersonen.Post;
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
    if (KindNummer <= 0) or not DataModule2.tblPersonen.FindKey([KindNummer]) then
    begin
      Inc(Result.Hinweise);
      Result.Protokoll.Hinweis(Knoten,
        'Kind nicht importiert; Eltern nicht zugeordnet.');
      Exit;
    end;
    BisherigerVater := DataModule2.tblPersonenVater.AsInteger;
    BisherigeMutter := DataModule2.tblPersonenMutter.AsInteger;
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
      DataModule2.tblPersonen.Edit;
      if (BisherigerVater = 0) and (AVater > 0) then
        DataModule2.tblPersonenVater.AsInteger := AVater;
      if (BisherigeMutter = 0) and (AMutter > 0) then
        DataModule2.tblPersonenMutter.AsInteger := AMutter;
      DataModule2.tblPersonen.Post;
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
    DataModule2.tblEhen.Append;
    DataModule2.tblEhenNummer.AsInteger := ANummer;
    DataModule2.tblEhenEpnum.AsInteger := APartner;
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
        if DataModule2.tblEhenVerbind.AsString = '' then
          DataModule2.tblEhenVerbind.AsString := EheVerbindungVerlobung;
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
        DataModule2.tblEhenVerbind.AsString := EheVerbindungEheschliessung;
        if SameText(Ereignis.Typ, 'CIVIL') then
        begin
          DataModule2.tblEhenSatag.AsString := Tag;
          DataModule2.tblEhenSamonat.AsString := Monat;
          DataModule2.tblEhenSajahr.AsString := Jahr;
          if Ortsname <> '' then DataModule2.tblEhenSaort.AsString := Ortsname;
        end
        else
        begin
          DataModule2.tblEhenHtag.AsString := Tag;
          DataModule2.tblEhenHmonat.AsString := Monat;
          DataModule2.tblEhenHjahr.AsString := Jahr;
          if Ortsname <> '' then DataModule2.tblEhenHort.AsString := Ortsname;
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
        DataModule2.tblEhenSchtag.AsString := Tag;
        DataModule2.tblEhenSchmonat.AsString := Monat;
        DataModule2.tblEhenSchjahr.AsString := Jahr;
        if Ortsname <> '' then DataModule2.tblEhenSchort.AsString := Ortsname;
      end;
    end;
    QuellenUebernehmen(F.Quellen, True, QuellTabelle, Notizen, Notizen, Result,
      AZaehleHinweise, False);
    DataModule2.tblEhen.Post;
    if (Notizen.Count > 0) and DataModule2.tblPersonen.FindKey([ANummer]) then
    begin
      DataModule2.tblPersonen.Edit;
      for K := 0 to Notizen.Count - 1 do
        VirtuellenKommentarErgaenzen('Familie: ' + Notizen[K]);
      DataModule2.tblPersonen.Post;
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
        DataModule2.tblPersonen.FindKey([ANummer]) then
      begin
        DataModule2.tblPersonen.Edit;
        for K := 0 to Texte.Count - 1 do
          VirtuellenKommentarErgaenzen('Familie: ' + Texte[K]);
        DataModule2.tblPersonen.Post;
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
        if (Nummer <= 0) or not DataModule2.tblPersonen.FindKey([Nummer]) then Continue;
        Abschnitt := 'Wohnort (Familie):';
        for N := 0 to Zeilen.Count - 1 do
          Abschnitt := Abschnitt + #13#10 + Zeilen[N];
        DataModule2.tblPersonen.Edit;
        KommentarErgaenzen(Abschnitt);
        DataModule2.tblPersonen.Post;
      end;
    finally
      Zeilen.Free;
    end;
  end;

begin
  if GetACP = 65001 then
    raise Exception.Create('Die BDE-Zeichenkodierung ist bei aktivem UTF-8 ' +
      'als Windows-Systemcodepage nicht ausreichend geprueft. Es wurden keine Daten importiert.');
  if HatAnsiZeichenverlust(ADokument.Wurzel) and not AErlaubeBDEZeichenverlust then
    raise EBDEZeichenverlust.Create(
      'Die GEDCOM-Datei enthaelt Zeichen ausserhalb der lokalen ANSI-Zeichenkodierung. ' +
      'Es wurden keine Daten importiert.');
  PruefeImportTabellen;
  Datenbank := DataModule2.tblPersonen.OpenDatabase;
  try
    if Datenbank.InTransaction then
      raise Exception.Create(IEGedcomTransaktionAktiv);
  finally
    DataModule2.tblPersonen.CloseDatabase(Datenbank);
  end;
  BDEVerlust := PruefeBDEZeichenkodierung(AModell);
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
  EhenWiederhergestellt := False;
  AlterEhenIndex := DataModule2.tblEhen.IndexName;
  AlterPersonenIndex := DataModule2.tblPersonen.IndexName;
  AltePersonenIndexfelder := DataModule2.tblPersonen.IndexFieldNames;
  AlterEhenMaster := DataModule2.tblEhen.MasterSource;
  try
    DataModule2.BeginnePersonenLadevorgang;
    try
      DataModule2.tblPersonen.Open;
      DataModule2.tblEhen.MasterSource := nil;
      DataModule2.tblEhen.Open;
      DataModule2.tblAdoptionen.Open;
      QuellTabelle := KopieTabelle(DataModule2.tblGedcomQuellenTitel, 'tit');
      OrtTabelle := KopieTabelle(DataModule2.tblOrte, 'ort_');
      DataModule2.tblPersonen.DisableControls;
      try
        DataModule2.tblEhen.DisableControls;
        try
      Datenbank := DataModule2.tblPersonen.OpenDatabase;
      try
        if Datenbank.InTransaction then
          raise Exception.Create(IEGedcomTransaktionAktiv);
        AlteIsolation := Datenbank.TransIsolation;
        Datenbank.TransIsolation := tiDirtyRead;
        try
          Datenbank.StartTransaction;
          try
      Hoechste := 0;
      DataModule2.tblPersonen.IndexName := '';
      DataModule2.tblPersonen.First;
      while not DataModule2.tblPersonen.Eof do
      begin
        if DataModule2.tblPersonenNummer.AsInteger > Hoechste then
          Hoechste := DataModule2.tblPersonenNummer.AsInteger;
        DataModule2.tblPersonen.Next;
      end;

      for I := 0 to AModell.Personen.Count - 1 do
      begin
        P := TGedcomPerson(AModell.Personen[I]);
        Inc(Hoechste);
        Nummern.Add(P.Kennung + '=' + IntToStr(Hoechste));
        DataModule2.tblPersonen.Append;
        DataModule2.tblPersonenNummer.AsInteger := Hoechste;
        DataModule2.tblPersonenName.AsString := P.Name;
        DataModule2.tblPersonenVornamen.AsString := P.Vornamen;
        DataModule2.tblPersonenGeschlecht.AsString := LowerCase(
          Copy(P.Geschlecht, 1, 1));
        if SameText(P.Geschlecht, 'F') then
          DataModule2.tblPersonenGeschlecht.AsString := 'w'
        else if SameText(P.Geschlecht, 'U') then
          DataModule2.tblPersonenGeschlecht.AsString := 'x';
        NamenUebernehmen(P, Result);
        NotizenInKommentar(P.Notizen, '');
        TextfaktenInFeld(P.Rufnamen, DataModule2.tblPersonenRufname,
          'Rufname', Result);
        TextfaktenInFeld(P.Spitznamen, DataModule2.tblPersonenNamex,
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
        DataModule2.tblPersonenLebt.AsString := 'n';
        DataModule2.tblPersonen.Post;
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
            if DataModule2.tblPersonen.FindKey([Kind]) then
            begin
              DataModule2.tblPersonen.Edit;
              DataModule2.tblPersonenVater.AsInteger := Mann;
              DataModule2.tblPersonenMutter.AsInteger := Frau;
              DataModule2.tblPersonen.Post;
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
            DataModule2.tblAdoptionen.Append;
            DataModule2.tblAdoptionenNummer.AsInteger := Kind;
            DataModule2.tblAdoptionenAv.AsInteger := AdoptivVater;
            DataModule2.tblAdoptionenAm.AsInteger := AdoptivMutter;
            DataModule2.tblAdoptionen.Post;
            if DataModule2.tblPersonen.FindKey([Kind]) then
            begin
              DataModule2.tblPersonen.Edit;
              if AdoptivVater > 0 then DataModule2.tblPersonenKistat.AsString := 'V';
              if AdoptivMutter > 0 then
                DataModule2.tblPersonenKistat.AsString :=
                  DataModule2.tblPersonenKistat.AsString + 'M';
              DataModule2.tblPersonen.Post;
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
            Datenbank.Commit;
          except
            on E: Exception do
            begin
              Abbruchfehler := '';
              VerwerfeTabellenaenderung(DataModule2.tblPersonen);
              VerwerfeTabellenaenderung(DataModule2.tblEhen);
              VerwerfeTabellenaenderung(DataModule2.tblAdoptionen);
              VerwerfeTabellenaenderung(QuellTabelle);
              VerwerfeTabellenaenderung(OrtTabelle);
              try
                if Datenbank.InTransaction then
                begin
                  Datenbank.Rollback;
                  Zurueckgerollt := True;
                end;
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
          Datenbank.TransIsolation := AlteIsolation;
        end;
      finally
        DataModule2.tblPersonen.CloseDatabase(Datenbank);
      end;
        finally
          try
            try
              if Zurueckgerollt then
              begin
                DataModule2.tblPersonen.Refresh;
                if AltePersonenIndexfelder <> '' then
                  DataModule2.tblPersonen.IndexFieldNames := AltePersonenIndexfelder
                else
                  DataModule2.tblPersonen.IndexName := AlterPersonenIndex;
              end;
            finally
              try
                DataModule2.tblEhen.IndexName := AlterEhenIndex;
              finally
                DataModule2.tblEhen.MasterSource := AlterEhenMaster;
              end;
              EhenWiederhergestellt := True;
            end;
          finally
            DataModule2.tblEhen.EnableControls;
          end;
        end;
      finally
        DataModule2.tblPersonen.EnableControls;
      end;
    finally
      if not EhenWiederhergestellt then
        try
          DataModule2.tblEhen.IndexName := AlterEhenIndex;
        finally
          DataModule2.tblEhen.MasterSource := AlterEhenMaster;
        end;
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
    DataModule2.BeendePersonenLadevorgang;
    OrtTabelle.Free;
    QuellTabelle.Free;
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
