unit AHNGlobaleSucheModell;

{ Portierte Regeln der Globalen Suche. Die Referenz baut daraus einen
  SQL-String fuer BDE-TQuery; der Port wertet dieselben Kriterien im
  Speicher aus, weil DBParadox diese Joins und LIKE-Ausdruecke nicht
  ausfuehrt. Feldnamen, Datumsmarker und Trefferaufbereitung entsprechen
  der Referenz. }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHNGlobaleSucheVertrag;

const
  GlobaleSucheKriteriumAnzahl = 47;

function GlobaleSucheFeld(const ACaption: string;
  out AGehoertZuEhe: Boolean): string;
function NormalisiereGlobaleSucheVerknuepfung(const AWert: string;
  AHatVorherigen, AIstErsteZeile, AZweiteZeile: Boolean): string;
function ErzeugeGlobaleSucheAuftrag(
  const AEingaben: TGlobaleSucheZeilenEingaben;
  const AOrtFilter: string): TGlobaleSucheAuftrag;
function GlobaleSucheKriterienText(
  const AEingaben: TGlobaleSucheZeilenEingaben;
  const AOrtFilter: string): string;
function GlobaleSucheBrauchtEhe(const AAuftrag: TGlobaleSucheAuftrag): Boolean;
function GlobaleSucheBedingungPasst(const AFeldwert, AWert,
  ABedingung: string; AIstNumerisch: Boolean = False): Boolean;
function GlobaleSucheFeldwertPerson(const APerson: TGlobaleSuchePerson;
  const AFeld: string): string;
function GlobaleSucheFeldwertEhe(const AEhe: TGlobaleSucheEhe;
  const AFeld: string): string;
function GlobaleSucheKriteriumPasst(const APerson: TGlobaleSuchePerson;
  const AEhe: TGlobaleSucheEhe;
  const AKriterium: TGlobaleSucheKriterium): Boolean;
function GlobaleSucheOrtPasst(const APerson: TGlobaleSuchePerson;
  const AEhe: TGlobaleSucheEhe; const AOrt: string): Boolean;
function GlobaleSuchePartnerPasst(const APartnerName, APartnerBedingung,
  AEhePartnerName: string): Boolean;
function GlobaleSucheAuftragPasst(const APerson: TGlobaleSuchePerson;
  const AEhe: TGlobaleSucheEhe;
  const AAuftrag: TGlobaleSucheAuftrag): Boolean;
function GlobaleSucheExportDatum(const AIn: string): string;

implementation

uses SysUtils, StrUtils, LazUTF8;

type
  TFeldEintrag = record
    Caption: string;
    Feld: string;
    GehoertZuEhe: Boolean;
  end;

const
  Felder: array[0..GlobaleSucheKriteriumAnzahl - 1] of TFeldEintrag = (
    (Caption: 'Name'; Feld: 'name'; GehoertZuEhe: False),
    (Caption: 'and.Namensschreibw.'; Feld: 'namex'; GehoertZuEhe: False),
    (Caption: 'Vornamen'; Feld: 'vornamen'; GehoertZuEhe: False),
    (Caption: 'Rufname'; Feld: 'rufname'; GehoertZuEhe: False),
    (Caption: 'Geschlecht'; Feld: 'geschlecht'; GehoertZuEhe: False),
    (Caption: 'lebt'; Feld: 'lebt'; GehoertZuEhe: False),
    (Caption: 'Bekenntnis'; Feld: 'religion'; GehoertZuEhe: False),
    (Caption: 'Beruf'; Feld: 'beruf'; GehoertZuEhe: False),
    (Caption: 'Hofname'; Feld: 'hausname'; GehoertZuEhe: False),
    (Caption: 'ID-Nr.'; Feld: 'idnr'; GehoertZuEhe: False),
    (Caption: 'Geburt: Tag'; Feld: 'gebtag'; GehoertZuEhe: False),
    (Caption: 'Geburt: Monat'; Feld: 'gebmonat'; GehoertZuEhe: False),
    (Caption: 'Geburt: Jahr'; Feld: 'gebjahr'; GehoertZuEhe: False),
    (Caption: 'Geburtsort'; Feld: 'gebort'; GehoertZuEhe: False),
    (Caption: 'Taufe: Tag'; Feld: 'tauftag'; GehoertZuEhe: False),
    (Caption: 'Taufe: Monat'; Feld: 'taufmonat'; GehoertZuEhe: False),
    (Caption: 'Taufe: Jahr'; Feld: 'taufjahr'; GehoertZuEhe: False),
    (Caption: 'Taufort'; Feld: 'taufort'; GehoertZuEhe: False),
    (Caption: 'Taufpate'; Feld: 'taufpat'; GehoertZuEhe: False),
    (Caption: 'Lebensort'; Feld: 'lebensort'; GehoertZuEhe: False),
    (Caption: 'Tod: Tag'; Feld: 'sttag'; GehoertZuEhe: False),
    (Caption: 'Tod: Monat'; Feld: 'stmonat'; GehoertZuEhe: False),
    (Caption: 'Tod: Jahr'; Feld: 'stjahr'; GehoertZuEhe: False),
    (Caption: 'Sterbeort'; Feld: 'stort'; GehoertZuEhe: False),
    (Caption: 'Todesursache'; Feld: 'todesurs'; GehoertZuEhe: False),
    (Caption: 'Bestattung: Tag'; Feld: 'begtag'; GehoertZuEhe: False),
    (Caption: 'Bestattung: Monat'; Feld: 'begmonat'; GehoertZuEhe: False),
    (Caption: 'Bestattung: Jahr'; Feld: 'begjahr'; GehoertZuEhe: False),
    (Caption: 'Bestattungsort'; Feld: 'begort'; GehoertZuEhe: False),
    (Caption: 'Text'; Feld: 'kommentar'; GehoertZuEhe: False),
    (Caption: 'Verbindung'; Feld: 'verbind'; GehoertZuEhe: True),
    (Caption: 'K.Heirat: Tag'; Feld: 'htag'; GehoertZuEhe: True),
    (Caption: 'K.Heirat: Monat'; Feld: 'hmonat'; GehoertZuEhe: True),
    (Caption: 'K.Heirat: Jahr'; Feld: 'hjahr'; GehoertZuEhe: True),
    (Caption: 'K.Heiratsort'; Feld: 'hort'; GehoertZuEhe: True),
    (Caption: 'K.Trauzeuge'; Feld: 'trauz'; GehoertZuEhe: True),
    (Caption: 'S.Heirat: Tag'; Feld: 'satag'; GehoertZuEhe: True),
    (Caption: 'S.Heirat: Monat'; Feld: 'samonat'; GehoertZuEhe: True),
    (Caption: 'S.Heirat: Jahr'; Feld: 'sajahr'; GehoertZuEhe: True),
    (Caption: 'S.Heiratsort'; Feld: 'saort'; GehoertZuEhe: True),
    (Caption: 'S.Trauzeuge'; Feld: 'satrauz'; GehoertZuEhe: True),
    (Caption: 'Scheidung: Tag'; Feld: 'schtag'; GehoertZuEhe: True),
    (Caption: 'Scheidung: Monat'; Feld: 'schmonat'; GehoertZuEhe: True),
    (Caption: 'Scheidung: Jahr'; Feld: 'schjahr'; GehoertZuEhe: True),
    (Caption: 'Scheidungsort'; Feld: 'schort'; GehoertZuEhe: True),
    (Caption: 'Datensatz-Nr.'; Feld: 'nummer'; GehoertZuEhe: False),
    (Caption: 'Partner-Name'; Feld: ''; GehoertZuEhe: False)
  );

function GlobaleSucheFeld(const ACaption: string;
  out AGehoertZuEhe: Boolean): string;
var
  I: Integer;
  Caption: string;
begin
  Result := '';
  AGehoertZuEhe := False;
  Caption := Trim(ACaption);
  if Caption = '' then Exit;
  for I := Low(Felder) to High(Felder) do
    if SameText(Caption, Felder[I].Caption) then
    begin
      Result := Felder[I].Feld;
      AGehoertZuEhe := Felder[I].GehoertZuEhe;
      Exit;
    end;
end;

function NormalisiereGlobaleSucheVerknuepfung(const AWert: string;
  AHatVorherigen, AIstErsteZeile, AZweiteZeile: Boolean): string;
begin
  Result := AWert;
  if AIstErsteZeile then
  begin
    Result := 'and';
    Exit;
  end;
  if Trim(AWert) = '' then
    Result := 'and'
  else if SameText(Trim(AWert), 'und') then
    Result := 'and'
  else if SameText(Trim(AWert), 'nicht') then
  begin
    if AHatVorherigen then
      Result := 'and not'
    else if AZweiteZeile then
      Result := 'not'
    else
      Result := 'and not';
  end
  else if SameText(Trim(AWert), 'oder') then
    Result := 'or';
end;

function ErzeugeGlobaleSucheAuftrag(
  const AEingaben: TGlobaleSucheZeilenEingaben;
  const AOrtFilter: string): TGlobaleSucheAuftrag;
var
  I, Count: Integer;
  Feld: string;
  GehoertZuEhe: Boolean;
  HatVorherigen: Boolean;
  Verknuepfung: string;
  Kriterium: TGlobaleSucheKriterium;
begin
  Result := Default(TGlobaleSucheAuftrag);
  Result.OrtFilter := AOrtFilter;
  Result.Kriterien := nil;
  Count := 0;
  HatVorherigen := Trim(AOrtFilter) <> '';
  for I := Low(AEingaben) to High(AEingaben) do
  begin
    if SameText(Trim(AEingaben[I].Feld), 'Partner-Name') then
    begin
      Result.PartnerName := AEingaben[I].Wert;
      Result.PartnerBedingung := AEingaben[I].Bedingung;
      Continue;
    end;
    if (Trim(AEingaben[I].Feld) = '') or
       (AEingaben[I].Bedingung = '') then
      Continue;
    Feld := GlobaleSucheFeld(AEingaben[I].Feld, GehoertZuEhe);
    if Feld = '' then
      Continue;
    if I = Low(AEingaben) then
      Verknuepfung := NormalisiereGlobaleSucheVerknuepfung(
        AEingaben[I].Verknuepfung, HatVorherigen, True, False)
    else
      Verknuepfung := NormalisiereGlobaleSucheVerknuepfung(
        AEingaben[I].Verknuepfung, HatVorherigen, False,
        I = Low(AEingaben) + 1);
    Kriterium := Default(TGlobaleSucheKriterium);
    Kriterium.Verknuepfung := Verknuepfung;
    Kriterium.Negiert := Pos('not', LowerCase(Verknuepfung)) > 0;
    Kriterium.Feld := Feld;
    Kriterium.GehoertZuEhe := GehoertZuEhe;
    Kriterium.Bedingung := AEingaben[I].Bedingung;
    Kriterium.Wert := AEingaben[I].Wert;
    if Count = Length(Result.Kriterien) then
    begin
      if Count = 0 then
        SetLength(Result.Kriterien, 4)
      else
        SetLength(Result.Kriterien, Count * 2);
    end;
    Result.Kriterien[Count] := Kriterium;
    Inc(Count);
    HatVorherigen := True;
  end;
  SetLength(Result.Kriterien, Count);
end;

function GlobaleSucheKriterienText(
  const AEingaben: TGlobaleSucheZeilenEingaben;
  const AOrtFilter: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(AEingaben) to High(AEingaben) do
  begin
    if Trim(AEingaben[I].Feld) = '' then Continue;
    if I = Low(AEingaben) then
      Result := Trim(AOrtFilter) + #$A7 + AEingaben[I].Feld + '%' +
        AEingaben[I].Bedingung + '%' + AEingaben[I].Wert
    else
      Result := Result + #$A7 + AEingaben[I].Verknuepfung + '%' +
        AEingaben[I].Feld + '%' + AEingaben[I].Bedingung + '%' +
        AEingaben[I].Wert;
  end;
end;

function GlobaleSucheBrauchtEhe(const AAuftrag: TGlobaleSucheAuftrag): Boolean;
var
  I: Integer;
begin
  for I := 0 to High(AAuftrag.Kriterien) do
    if AAuftrag.Kriterien[I].GehoertZuEhe then
      Exit(True);
  Result := False;
end;

function GlobaleSucheBedingungPasst(const AFeldwert, AWert,
  ABedingung: string; AIstNumerisch: Boolean): Boolean;
var
  Links, Rechts: string;
  LI, RI: Int64;
  Bedingung: string;
begin
  Bedingung := Trim(ABedingung);
  if SameText(Bedingung, 'in') then
  begin
    Result := Pos(UTF8LowerCase(AWert), UTF8LowerCase(AFeldwert)) > 0;
    Exit;
  end;
  Links := TrimRight(AFeldwert);
  Rechts := AWert;
  if AIstNumerisch and TryStrToInt64(Trim(Links), LI) and
     TryStrToInt64(Trim(Rechts), RI) then
  begin
    if Bedingung = '=' then Result := LI = RI
    else if Bedingung = '>' then Result := LI > RI
    else if Bedingung = '<' then Result := LI < RI
    else if Bedingung = '>=' then Result := LI >= RI
    else if Bedingung = '<=' then Result := LI <= RI
    else if Bedingung = '<>' then Result := LI <> RI
    else Result := False;
    Exit;
  end;
  Links := UTF8LowerCase(Links);
  Rechts := UTF8LowerCase(Rechts);
  if Bedingung = '=' then Result := Links = Rechts
  else if Bedingung = '>' then Result := Links > Rechts
  else if Bedingung = '<' then Result := Links < Rechts
  else if Bedingung = '>=' then Result := Links >= Rechts
  else if Bedingung = '<=' then Result := Links <= Rechts
  else if Bedingung = '<>' then Result := Links <> Rechts
  else Result := False;
end;

function GlobaleSucheFeldwertPerson(const APerson: TGlobaleSuchePerson;
  const AFeld: string): string;
begin
  if SameText(AFeld, 'nummer') then Result := IntToStr(APerson.Nummer)
  else if SameText(AFeld, 'name') then Result := APerson.Name
  else if SameText(AFeld, 'namex') then Result := APerson.Namex
  else if SameText(AFeld, 'vornamen') then Result := APerson.Vornamen
  else if SameText(AFeld, 'rufname') then Result := APerson.Rufname
  else if SameText(AFeld, 'geschlecht') then Result := APerson.Geschlecht
  else if SameText(AFeld, 'lebt') then Result := APerson.Lebt
  else if SameText(AFeld, 'religion') then Result := APerson.Religion
  else if SameText(AFeld, 'beruf') then Result := APerson.Beruf
  else if SameText(AFeld, 'hausname') then Result := APerson.Hausname
  else if SameText(AFeld, 'idnr') then Result := APerson.IDNR
  else if SameText(AFeld, 'gebtag') then Result := APerson.Gebtag
  else if SameText(AFeld, 'gebmonat') then Result := APerson.Gebmonat
  else if SameText(AFeld, 'gebjahr') then Result := APerson.Gebjahr
  else if SameText(AFeld, 'gebort') then Result := APerson.Gebort
  else if SameText(AFeld, 'tauftag') then Result := APerson.Tauftag
  else if SameText(AFeld, 'taufmonat') then Result := APerson.Taufmonat
  else if SameText(AFeld, 'taufjahr') then Result := APerson.Taufjahr
  else if SameText(AFeld, 'taufort') then Result := APerson.Taufort
  else if SameText(AFeld, 'taufpat') then Result := APerson.Taufpat
  else if SameText(AFeld, 'lebensort') then Result := APerson.Lebensort
  else if SameText(AFeld, 'sttag') then Result := APerson.Sttag
  else if SameText(AFeld, 'stmonat') then Result := APerson.Stmonat
  else if SameText(AFeld, 'stjahr') then Result := APerson.Stjahr
  else if SameText(AFeld, 'stort') then Result := APerson.Stort
  else if SameText(AFeld, 'todesurs') then Result := APerson.Todesurs
  else if SameText(AFeld, 'begtag') then Result := APerson.Begtag
  else if SameText(AFeld, 'begmonat') then Result := APerson.Begmonat
  else if SameText(AFeld, 'begjahr') then Result := APerson.Begjahr
  else if SameText(AFeld, 'begort') then Result := APerson.Begort
  else if SameText(AFeld, 'kommentar') then Result := APerson.Kommentar
  else Result := '';
end;

function GlobaleSucheFeldwertEhe(const AEhe: TGlobaleSucheEhe;
  const AFeld: string): string;
begin
  if SameText(AFeld, 'verbind') then Result := AEhe.Verbind
  else if SameText(AFeld, 'htag') then Result := AEhe.Htag
  else if SameText(AFeld, 'hmonat') then Result := AEhe.Hmonat
  else if SameText(AFeld, 'hjahr') then Result := AEhe.Hjahr
  else if SameText(AFeld, 'hort') then Result := AEhe.Hort
  else if SameText(AFeld, 'trauz') then Result := AEhe.Trauz
  else if SameText(AFeld, 'satag') then Result := AEhe.Satag
  else if SameText(AFeld, 'samonat') then Result := AEhe.Samonat
  else if SameText(AFeld, 'sajahr') then Result := AEhe.Sajahr
  else if SameText(AFeld, 'saort') then Result := AEhe.Saort
  else if SameText(AFeld, 'satrauz') then Result := AEhe.Satrauz
  else if SameText(AFeld, 'schtag') then Result := AEhe.Schtag
  else if SameText(AFeld, 'schmonat') then Result := AEhe.Schmonat
  else if SameText(AFeld, 'schjahr') then Result := AEhe.Schjahr
  else if SameText(AFeld, 'schort') then Result := AEhe.Schort
  else Result := '';
end;

function GlobaleSucheKriteriumPasst(const APerson: TGlobaleSuchePerson;
  const AEhe: TGlobaleSucheEhe;
  const AKriterium: TGlobaleSucheKriterium): Boolean;
var
  Wert: string;
begin
  if AKriterium.GehoertZuEhe then
    Wert := GlobaleSucheFeldwertEhe(AEhe, AKriterium.Feld)
  else
    Wert := GlobaleSucheFeldwertPerson(APerson, AKriterium.Feld);
  Result := GlobaleSucheBedingungPasst(Wert, AKriterium.Wert,
    AKriterium.Bedingung, SameText(AKriterium.Feld, 'nummer'));
  if AKriterium.Negiert then
    Result := not Result;
end;

function BeginntMitText(const AText, APraefix: string): Boolean;
var
  L, P: string;
begin
  L := UTF8LowerCase(AText);
  P := UTF8LowerCase(APraefix);
  Result := Copy(L, 1, Length(P)) = P;
end;

function EnthaeltText(const AText, ATeil: string): Boolean;
begin
  Result := Pos(UTF8LowerCase(ATeil), UTF8LowerCase(AText)) > 0;
end;

function GlobaleSucheOrtPasst(const APerson: TGlobaleSuchePerson;
  const AEhe: TGlobaleSucheEhe; const AOrt: string): Boolean;
begin
  if Trim(AOrt) = '' then
  begin
    Result := True;
    Exit;
  end;
  Result := EnthaeltText(APerson.Lebensort, AOrt) or
    BeginntMitText(APerson.Gebort, AOrt) or
    BeginntMitText(APerson.Taufort, AOrt) or
    BeginntMitText(APerson.Stort, AOrt) or
    BeginntMitText(APerson.Begort, AOrt) or
    BeginntMitText(APerson.Beruf, AOrt) or
    BeginntMitText(AEhe.Hort, AOrt) or
    BeginntMitText(AEhe.Saort, AOrt) or
    BeginntMitText(AEhe.Schort, AOrt);
end;

function GlobaleSuchePartnerPasst(const APartnerName, APartnerBedingung,
  AEhePartnerName: string): Boolean;
begin
  if Trim(APartnerName) = '' then
  begin
    Result := True;
    Exit;
  end;
  if SameText(Trim(APartnerBedingung), '=') then
    Result := UTF8UpperCase(AEhePartnerName) = UTF8UpperCase(APartnerName)
  else if SameText(Trim(APartnerBedingung), 'in') then
    Result := Pos(APartnerName, AEhePartnerName) > 0
  else
    Result := False;
end;

function GlobaleSucheAuftragPasst(const APerson: TGlobaleSuchePerson;
  const AEhe: TGlobaleSucheEhe;
  const AAuftrag: TGlobaleSucheAuftrag): Boolean;
var
  I: Integer;
  AtomWert, GruppenWert: Boolean;
  HatGruppe, GruppenErfuellt: Boolean;
  IstOder: Boolean;
  Kriterium: TGlobaleSucheKriterium;

  procedure VerarbeiteAtom(AWert: Boolean; AIstOder: Boolean);
  begin
    if (not HatGruppe) or AIstOder then
    begin
      if HatGruppe and GruppenErfuellt then
        GruppenWert := True;
      if not HatGruppe then
        GruppenWert := False;
      GruppenErfuellt := AWert;
      HatGruppe := True;
    end
    else
      GruppenErfuellt := GruppenErfuellt and AWert;
  end;

begin
  if (Trim(AAuftrag.OrtFilter) = '') and
     (Length(AAuftrag.Kriterien) = 0) then
  begin
    Result := True;
    Exit;
  end;
  GruppenWert := False;
  GruppenErfuellt := True;
  HatGruppe := False;
  if Trim(AAuftrag.OrtFilter) <> '' then
  begin
    AtomWert := GlobaleSucheOrtPasst(APerson, AEhe, AAuftrag.OrtFilter);
    VerarbeiteAtom(AtomWert, False);
  end;
  for I := 0 to High(AAuftrag.Kriterien) do
  begin
    Kriterium := AAuftrag.Kriterien[I];
    AtomWert := GlobaleSucheKriteriumPasst(APerson, AEhe, Kriterium);
    IstOder := SameText(Trim(Kriterium.Verknuepfung), 'or');
    VerarbeiteAtom(AtomWert, IstOder);
  end;
  if HatGruppe and GruppenErfuellt then
    GruppenWert := True;
  Result := GruppenWert;
end;

function GlobaleSucheExportDatum(const AIn: string): string;
var
  S, Ergebnis: string;
  I: Integer;
begin
  S := AIn;
  Result := S;
  if Trim(S) = '..' then
  begin
    Result := '';
    Exit;
  end;
  if Copy(S, 1, 2) = 'HK' then
  begin
    Result := 'HK ' + Copy(S, 4, 7);
    Exit;
  end;
  if Pos('vo.r', S) > 0 then
  begin
    Result := Copy(S, 1, 2) + Copy(S, 4, 1) + ' ' + RightStr(S, 4);
    Exit;
  end;
  if Pos('na.ch', S) > 0 then
  begin
    Result := Copy(S, 1, 2) + Copy(S, 4, 2) + ' ' + RightStr(S, 4);
    Exit;
  end;
  if Trim(S) = '' then
  begin
    Result := '';
    Exit;
  end;
  while (Length(S) > 0) and ((S[1] = '.') or (S[1] = ' ')) do
    S := Copy(S, 2, 9);
  Result := S;
  if (Length(S) > 0) and (S[1] > '9') then
  begin
    Ergebnis := '';
    for I := 1 to Length(S) do
      if S[I] <> '.' then
        Ergebnis := Ergebnis + S[I];
    for I := 1 to Length(Ergebnis) do
      if Ergebnis[I] < ':' then
      begin
        Insert(' ', Ergebnis, I);
        Break;
      end;
    Result := Ergebnis;
  end;
end;

end.
