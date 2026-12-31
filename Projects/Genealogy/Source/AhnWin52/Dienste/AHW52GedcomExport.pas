unit AHW52GedcomExport;

{$mode objfpc}{$H+}
{$codepage utf8}

{ GEDCOM-5.5.1-Export des Ports. Liest den Mandanten ueber
  TDataModule2.ReadConfiguredGedcomDaten (nur lesend) und schreibt die Datei
  ueber die portierten Schreiber aus AHNGedcomExportSchreiber. Die tolerant
  behandelten Namen (Komma/Schraegstrich) und Datumsangaben stammen aus
  AHNGedcomExportModell und AHNHelpers. }

interface

uses SysUtils, Classes, AHNDatenmodul, AHNGedcomExportVertrag,
  AHNGedcomExportSchreiber, AHW52GedcomExportVertrag;

type
  TAHW52GedcomUmfang = (gguAlle, gguVorfahren, gguNachfahren);

  TAHW52GedcomExportOptionen = record
    Umfang: TAHW52GedcomUmfang;
    Proband: Integer;
    Generationen: Integer;
    Utf8: Boolean;
    TexteAusschliessen: Boolean;
    Absender: TGedcomAbsender;
  end;

{ Schreibt die GEDCOM-Datei fuer den geoeffneten Mandanten. Liefert False und
  AFehler, wenn keine Daten gelesen werden koennen oder das Schreiben
  fehlschlaegt; eine unvollstaendige Zieldatei wird dann entfernt. }
function SchreibeKonfigurierteGedcomDatei(AModule: TDataModule2;
  const ADatei: string; const AOptionen: TAHW52GedcomExportOptionen;
  out AFehler: string): Boolean;

implementation

uses AHNHelpers, AHNGedcomFamilienModell, AHNGedcomExportDienst;

type
  TPaar = record
    Fn: Integer;
    Fv, Fm, Fk, Vb: AnsiString;
    H, Ho, Htz, Hq, S, So, Stz, Sq, Sch, Scho, Schq: AnsiString;
  end;
  TPaare = array of TPaar;

  TPersonIndex = record
    Nummer: Integer;
    Index: Integer;
  end;
  TPersonIndexe = array of TPersonIndex;

function PaarVerbindung(const AVerbindung: string): AnsiString;
begin
  if SameText(Trim(AVerbindung), 'Verlobung') then
    Result := GedcomPaarVerlobung
  else
    Result := AnsiString(UpperCase(Copy(AVerbindung, 1, 1)));
end;

function HatNummer(const AListe: AnsiString; ANummer: Integer): Boolean;
begin
  Result := Pos(Zahl6(ANummer) + '*', AListe) > 0;
end;

function PersonenIndexBauen(const APersonen: TAHW52GedcomExportPersonen):
  TPersonIndexe;
var
  I, J: Integer;
  Temp: TPersonIndex;
begin
  Result := nil;
  SetLength(Result, Length(APersonen));
  for I := 0 to High(APersonen) do
  begin
    Result[I].Nummer := APersonen[I].Person.Nummer;
    Result[I].Index := I;
  end;
  for I := 1 to High(Result) do
  begin
    Temp := Result[I];
    J := I - 1;
    while (J >= 0) and (Result[J].Nummer > Temp.Nummer) do
    begin
      Result[J + 1] := Result[J];
      Dec(J);
    end;
    Result[J + 1] := Temp;
  end;
end;

function FindePerson(const AIndexe: TPersonIndexe; ANummer: Integer): Integer;
var
  Lo, Hi, Mid: Integer;
begin
  Lo := 0;
  Hi := High(AIndexe);
  while Lo <= Hi do
  begin
    Mid := (Lo + Hi) div 2;
    if AIndexe[Mid].Nummer = ANummer then
      Exit(AIndexe[Mid].Index);
    if AIndexe[Mid].Nummer < ANummer then
      Lo := Mid + 1
    else
      Hi := Mid - 1;
  end;
  Result := -1;
end;

procedure ErgaenzeKind(var APaar: TPaar; AKindNummer: Integer);
begin
  if Pos(Zahl6(AKindNummer) + '*', APaar.Fk) = 0 then
    APaar.Fk := APaar.Fk + Zahl6(AKindNummer) + '*';
end;

function FindePaar(const APaare: TPaare; const AFv, AFm: AnsiString): Integer;
var
  I: Integer;
begin
  for I := 0 to High(APaare) do
    if (APaare[I].Fv = AFv) and (APaare[I].Fm = AFm) then
      Exit(I);
  Result := -1;
end;

procedure BauePaare(const APersonen: TAHW52GedcomExportPersonen;
  const AEhen: TAHW52GedcomExportEhen;
  const AAdoptionen: TAHW52GedcomExportAdoptionen;
  out APaare: TPaare; out AAdoptionsVerweise: AnsiString);
var
  Indexe: TPersonIndexe;
  I, J, K, PaarIndex: Integer;
  Person: TAHW52GedcomExportPerson;
  Ehe: TAHW52GedcomExportEhe;
  Geschlecht: string;
  Fv, Fm, Fk, Zahl: AnsiString;
  Paar: TPaar;
  Adoption: TAHW52GedcomExportAdoption;

  function NeuesPaar(const AFv, AFm: AnsiString;
    const AEheDaten: TAHW52GedcomExportEhe): TPaar;
  begin
    Result := Default(TPaar);
    Inc(PaarIndex);
    Result.Fn := PaarIndex;
    Result.Fv := AFv;
    Result.Fm := AFm;
    if AEheDaten.Nummer > 0 then
    begin
      Result.H := GedcomDatum(AEheDaten.Ehe.Kirche.Tag,
        AEheDaten.Ehe.Kirche.Monat, AEheDaten.Ehe.Kirche.Jahr);
      Result.Ho := AEheDaten.Ehe.Kirche.Ort;
      Result.Htz := AEheDaten.Ehe.Kirche.Zeugen;
      Result.Hq := AEheDaten.Ehe.Quellen.Kirche;
      Result.S := GedcomDatum(AEheDaten.Ehe.Standesamt.Tag,
        AEheDaten.Ehe.Standesamt.Monat, AEheDaten.Ehe.Standesamt.Jahr);
      Result.So := AEheDaten.Ehe.Standesamt.Ort;
      Result.Stz := AEheDaten.Ehe.Standesamt.Zeugen;
      Result.Sq := AEheDaten.Ehe.Quellen.Standesamt;
      Result.Sch := GedcomDatum(AEheDaten.Ehe.Scheidung.Tag,
        AEheDaten.Ehe.Scheidung.Monat, AEheDaten.Ehe.Scheidung.Jahr);
      Result.Scho := AEheDaten.Ehe.Scheidung.Ort;
      Result.Schq := AEheDaten.Ehe.Quellen.Scheidung;
      Result.Vb := PaarVerbindung(AEheDaten.Ehe.Verbindung);
    end;
  end;

  procedure SammleKinder(var APaar: TPaar; AVater, AMutter: Integer);
  var
    C: Integer;
  begin
    for C := 0 to High(APersonen) do
      if (APersonen[C].Vater = AVater) and
         (APersonen[C].Mutter = AMutter) then
        ErgaenzeKind(APaar, APersonen[C].Person.Nummer);
  end;

begin
  APaare := nil;
  AAdoptionsVerweise := '';
  PaarIndex := 0;
  Indexe := PersonenIndexBauen(APersonen);
  for I := 0 to High(APersonen) do
  begin
    Person := APersonen[I];
    Geschlecht := UpperCase(Trim(Person.Person.Geschlecht));
    if not (Geschlecht = 'M') and not (Geschlecht = 'W') then
      Continue;
    for J := 0 to High(AEhen) do
    begin
      Ehe := AEhen[J];
      if (Ehe.Nummer <> Person.Person.Nummer) or (Ehe.Epnum <= 0) then
        Continue;
      if FindePerson(Indexe, Ehe.Epnum) < 0 then
        Continue;
      if Geschlecht = 'M' then
      begin
        Fv := Zahl6(Person.Person.Nummer);
        Fm := Zahl6(Ehe.Epnum);
      end
      else
      begin
        Fv := Zahl6(Ehe.Epnum);
        Fm := Zahl6(Person.Person.Nummer);
      end;
      if FindePaar(APaare, Fv, Fm) >= 0 then
        Continue;
      Paar := NeuesPaar(Fv, Fm, Ehe);
      if Geschlecht = 'M' then
        SammleKinder(Paar, Person.Person.Nummer, Ehe.Epnum)
      else
        SammleKinder(Paar, Ehe.Epnum, Person.Person.Nummer);
      SetLength(APaare, Length(APaare) + 1);
      APaare[High(APaare)] := Paar;
    end;
    if Geschlecht = 'M' then
    begin
      Fk := '';
      for K := 0 to High(APersonen) do
        if (APersonen[K].Vater = Person.Person.Nummer) and
           (APersonen[K].Mutter = 0) then
          Fk := Fk + Zahl6(APersonen[K].Person.Nummer) + '*';
      if Trim(Fk) <> '' then
      begin
        Paar := NeuesPaar(Zahl6(Person.Person.Nummer), '000000',
          Default(TAHW52GedcomExportEhe));
        Paar.Fk := Fk;
        SetLength(APaare, Length(APaare) + 1);
        APaare[High(APaare)] := Paar;
      end;
    end
    else if Geschlecht = 'W' then
    begin
      Fk := '';
      for K := 0 to High(APersonen) do
        if (APersonen[K].Mutter = Person.Person.Nummer) and
           (APersonen[K].Vater = 0) then
          Fk := Fk + Zahl6(APersonen[K].Person.Nummer) + '*';
      if Trim(Fk) <> '' then
      begin
        Paar := NeuesPaar('000000', Zahl6(Person.Person.Nummer),
          Default(TAHW52GedcomExportEhe));
        Paar.Fk := Fk;
        SetLength(APaare, Length(APaare) + 1);
        APaare[High(APaare)] := Paar;
      end;
    end;
  end;
  for I := 0 to High(AAdoptionen) do
  begin
    Adoption := AAdoptionen[I];
    if Adoption.Nummer <= 0 then
      Continue;
    Fv := Zahl6(Adoption.Av);
    Fm := Zahl6(Adoption.Am);
    J := FindePaar(APaare, Fv, Fm);
    if J >= 0 then
    begin
      ErgaenzeKind(APaare[J], Adoption.Nummer);
      Zahl := Zahl6(APaare[J].Fn);
    end
    else
    begin
      Paar := NeuesPaar(Fv, Fm, Default(TAHW52GedcomExportEhe));
      Paar.Fk := Zahl6(Adoption.Nummer) + '*';
      Paar.Vb := 'A';
      SetLength(APaare, Length(APaare) + 1);
      APaare[High(APaare)] := Paar;
      Zahl := Zahl6(Paar.Fn);
    end;
    AAdoptionsVerweise := AAdoptionsVerweise + Zahl6(Adoption.Nummer) + '*' +
      Zahl + '#';
  end;
end;

procedure SchreibePersonFamilienverweise(ADatei: TGedcomDatei;
  const APaare: TPaare; const APerson: TAHW52GedcomExportPerson);
var
  Schreiber: TGedcomFamilienverweisSchreiber;
  Gemeldet: TStringList;
  I: Integer;
  Nummer, Kind: AnsiString;

  procedure MeldeEinmal(AKind: Boolean; AFn: Integer);
  var
    Schluessel: string;
  begin
    if AKind then Schluessel := 'K' else Schluessel := 'P';
    Schluessel := Schluessel + IntToStr(AFn);
    if Gemeldet.IndexOf(Schluessel) >= 0 then Exit;
    Gemeldet.Add(Schluessel);
    Schreiber.Schreibe(AKind, AnsiString(IntToStr(AFn)));
  end;

begin
  Schreiber := TGedcomFamilienverweisSchreiber.Create(ADatei);
  Gemeldet := TStringList.Create;
  try
    Nummer := Zahl6(APerson.Person.Nummer);
    for I := 0 to High(APaare) do
      if (APaare[I].Fv = Nummer) or (APaare[I].Fm = Nummer) then
        MeldeEinmal(False, APaare[I].Fn);
    Kind := Nummer + '*';
    if APerson.Vater > 0 then
      for I := 0 to High(APaare) do
        if (APaare[I].Fv = Zahl6(APerson.Vater)) and
           ((APaare[I].Fm = Zahl6(APerson.Mutter)) or
            (APaare[I].Fm = '000000')) and
           (Pos(Kind, APaare[I].Fk) > 0) then
          MeldeEinmal(True, APaare[I].Fn);
    if APerson.Mutter > 0 then
      for I := 0 to High(APaare) do
        if (APaare[I].Fm = Zahl6(APerson.Mutter)) and
           ((APaare[I].Fv = Zahl6(APerson.Vater)) or
            (APaare[I].Fv = '000000')) and
           (Pos(Kind, APaare[I].Fk) > 0) then
          MeldeEinmal(True, APaare[I].Fn);
  finally
    Gemeldet.Free;
    Schreiber.Free;
  end;
end;

procedure SchreibeAdoptionsVerweis(ADatei: TGedcomDatei;
  const AVerweise: AnsiString; ANummer: Integer);
var
  Zeile: AnsiString;
  PosIndex: Integer;
begin
  if Trim(AVerweise) = '' then Exit;
  Zeile := Zahl6(ANummer) + '*';
  PosIndex := Pos(Zeile, AVerweise);
  if PosIndex = 0 then Exit;
  ADatei.SchreibeZeile('1 ADOP');
  ADatei.SchreibeZeile('2 FAMC @F' +
    IntToStr(StrToInt(Copy(AVerweise, PosIndex + 7, 6))) + '@');
end;

procedure SchreibeOrtsListe(ADatei: TGedcomDatei; AModule: TDataModule2;
  const AOrtsliste: AnsiString; AUtf8, AVorfahren: Boolean);
var
  I, Anzahl, Nummer: Integer;
begin
  Anzahl := Round(Length(AOrtsliste) / 7);
  for I := 1 to Anzahl do
  begin
    Nummer := StrToInt(Copy(AOrtsliste, 7 * (I - 1) + 1, 6));
    SchreibeGedcomOrt(ADatei, Nummer, AModule.LeseGedcomExportOrt(Nummer),
      AUtf8, AVorfahren);
  end;
end;

procedure SchreibeQuellenListe(ADatei: TGedcomDatei; AModule: TDataModule2;
  const AQuellenliste: AnsiString; AUtf8, AVorfahren: Boolean);
var
  Reihenfolge: TStringList;
  I, Anzahl, Satznummer: Integer;
  Quelle: TGedcomExportQuelle;
begin
  Anzahl := AModule.GedcomQuellenAnzahl;
  if Anzahl <= 0 then Exit;
  Reihenfolge := TStringList.Create;
  try
    for I := 1 to Anzahl do
    begin
      Quelle := AModule.LeseGedcomExportQuelle(I);
      Reihenfolge.AddObject(Quelle.Titel, TObject(PtrInt(I)));
    end;
    Reihenfolge.Sort;
    for I := 0 to Reihenfolge.Count - 1 do
    begin
      Satznummer := PtrInt(Reihenfolge.Objects[I]);
      Quelle := AModule.LeseGedcomExportQuelle(Satznummer);
      if AVorfahren and
         (Pos(Zahl6(Quelle.Nummer) + '*', AQuellenliste) = 0) then
        Continue;
      SchreibeGedcomQuelle(ADatei, Quelle, AUtf8, AVorfahren);
    end;
  finally
    Reihenfolge.Free;
  end;
end;

procedure SchreibeAllePersonen(ADatei: TGedcomDatei; AModule: TDataModule2;
  const APersonen: TAHW52GedcomExportPersonen;
  const AEhen: TAHW52GedcomExportEhen;
  const AAdoptionen: TAHW52GedcomExportAdoptionen;
  const AOptionen: TAHW52GedcomExportOptionen);
var
  Paare: TPaare;
  AdoptionsVerweise, Ortsliste, QuellenListe: AnsiString;
  I, NotizMerker, NotizIndex: Integer;
  Person: TAHW52GedcomExportPerson;
  Paar: TPaar;
  ExportPaar: TGedcomExportPaar;
  Zeilen: TStringList;
begin
  BauePaare(APersonen, AEhen, AAdoptionen, Paare, AdoptionsVerweise);
  Ortsliste := '';
  QuellenListe := '';
  Zeilen := TStringList.Create;
  try
    for I := 0 to High(APersonen) do
    begin
      Person := APersonen[I];
      NotizMerker := 0;
      SchreibeGedcomPersonKennung(ADatei, Person.Person.Nummer);
      SchreibeGedcomPersonFelder(ADatei, Person.Person, AOptionen.Utf8, False);
      if Trim(Person.Person.Quelle) <> '' then
        SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
          Person.Person.Quelle, True, nil);
      if SchreibeGedcomPersonEreigniskopf(ADatei, Person.Geburt) then
      begin
        SchreibeGedcomEreignisOrtMitVerweis(AModule, ADatei, Person.Geburt.Ort,
          Ortsliste, AOptionen.Utf8);
        if Trim(Person.Person.Geburtsquelle) <> '' then
          SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
            Person.Person.Geburtsquelle, False, nil);
      end;
      if SchreibeGedcomPersonEreigniskopf(ADatei, Person.Taufe) then
      begin
        SchreibeGedcomEreignisOrtMitVerweis(AModule, ADatei, Person.Taufe.Ort,
          Ortsliste, AOptionen.Utf8);
        if Trim(Person.Person.Taufquelle) <> '' then
          SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
            Person.Person.Taufquelle, False, nil);
      end;
      SchreibeGedcomTaufpaten(ADatei, Person.Person, AOptionen.Utf8);
      if SchreibeGedcomPersonEreigniskopf(ADatei, Person.Tod) then
      begin
        SchreibeGedcomEreignisOrtMitVerweis(AModule, ADatei, Person.Tod.Ort,
          Ortsliste, AOptionen.Utf8);
        if Trim(Person.Person.Sterbequelle) <> '' then
          SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
            Person.Person.Sterbequelle, False, nil);
        SchreibeGedcomTodesursache(ADatei, Person.Person, AOptionen.Utf8);
      end;
      if SchreibeGedcomPersonEreigniskopf(ADatei, Person.Bestattung) then
      begin
        SchreibeGedcomEreignisOrtMitVerweis(AModule, ADatei,
          Person.Bestattung.Ort, Ortsliste, AOptionen.Utf8);
      end;
      if Trim(Person.Person.Bestattungsquelle) <> '' then
        SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
          Person.Person.Bestattungsquelle, False, nil);
      SchreibeGedcomWohnsitz(ADatei, Person.Person, AOptionen.Utf8, False);
      SchreibeGedcomPersonZusatzNotizen(ADatei, Person.Person, NotizMerker,
        AOptionen.Utf8, False);
      if (not AOptionen.TexteAusschliessen) and (Person.Kommentar <> '') then
      begin
        Zeilen.Clear;
        Zeilen.Text := Person.Kommentar;
        NotizIndex := 1;
        SchreibeGedcomKommentar(ADatei, Zeilen, NotizMerker, NotizIndex,
          AOptionen.Utf8, False);
      end;
      SchreibePersonFamilienverweise(ADatei, Paare, Person);
      SchreibeAdoptionsVerweis(ADatei, AdoptionsVerweise,
        Person.Person.Nummer);
    end;
    for I := 0 to High(Paare) do
    begin
      Paar := Paare[I];
      ExportPaar := Default(TGedcomExportPaar);
      ExportPaar.Nummer := IntToStr(Paar.Fn);
      ExportPaar.Vater := Paar.Fv;
      ExportPaar.Mutter := Paar.Fm;
      ExportPaar.Kinder := Paar.Fk;
      ExportPaar.Verbindung := Paar.Vb;
      ExportPaar.Kirche.Datum := Paar.H;
      ExportPaar.Kirche.Ort := Paar.Ho;
      ExportPaar.Kirche.Zeugen := Paar.Htz;
      ExportPaar.Kirche.Quelle := Paar.Hq;
      ExportPaar.Standesamt.Datum := Paar.S;
      ExportPaar.Standesamt.Ort := Paar.So;
      ExportPaar.Standesamt.Zeugen := Paar.Stz;
      ExportPaar.Standesamt.Quelle := Paar.Sq;
      ExportPaar.Scheidung.Datum := Paar.Sch;
      ExportPaar.Scheidung.Ort := Paar.Scho;
      ExportPaar.Scheidung.Zeugen := '';
      ExportPaar.Scheidung.Quelle := Paar.Schq;
      SchreibeGedcomPaarFamilienkopf(ADatei, ExportPaar);
      SchreibeGedcomPaarEreignisse(AModule, ADatei, ExportPaar, Ortsliste,
        AOptionen.Utf8);
    end;
    SchreibeOrtsListe(ADatei, AModule, Ortsliste, AOptionen.Utf8, False);
    SchreibeQuellenListe(ADatei, AModule, QuellenListe, AOptionen.Utf8, False);
  finally
    Zeilen.Free;
  end;
end;

function SammleVorfahren(const APersonen: TAHW52GedcomExportPersonen;
  const AIndexe: TPersonIndexe; AProband, AGenerationen: Integer):
  TAHW52GedcomExportPersonen;
var
  Frontier, NextFrontier: array of Integer;
  FrontierAnzahl, NextAnzahl: Integer;
  Gesehen: AnsiString;
  Gen, I, PIdx: Integer;
begin
  Frontier := nil;
  NextFrontier := nil;
  Result := nil;
  if AGenerationen < 1 then AGenerationen := 1;
  I := FindePerson(AIndexe, AProband);
  if I < 0 then Exit;
  SetLength(Frontier, 8);
  Frontier[0] := I;
  FrontierAnzahl := 1;
  Gesehen := '';
  for Gen := 1 to AGenerationen do
  begin
    SetLength(NextFrontier, 8);
    NextAnzahl := 0;
    for I := 0 to FrontierAnzahl - 1 do
    begin
      if HatNummer(Gesehen, APersonen[Frontier[I]].Person.Nummer) then
        Continue;
      Gesehen := Gesehen + Zahl6(APersonen[Frontier[I]].Person.Nummer) + '*';
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := APersonen[Frontier[I]];
      if Gen < AGenerationen then
      begin
        if APersonen[Frontier[I]].Vater > 0 then
        begin
          PIdx := FindePerson(AIndexe, APersonen[Frontier[I]].Vater);
          if PIdx >= 0 then
          begin
            if NextAnzahl >= Length(NextFrontier) then
              SetLength(NextFrontier, NextAnzahl * 2 + 8);
            NextFrontier[NextAnzahl] := PIdx;
            Inc(NextAnzahl);
          end;
        end;
        if APersonen[Frontier[I]].Mutter > 0 then
        begin
          PIdx := FindePerson(AIndexe, APersonen[Frontier[I]].Mutter);
          if PIdx >= 0 then
          begin
            if NextAnzahl >= Length(NextFrontier) then
              SetLength(NextFrontier, NextAnzahl * 2 + 8);
            NextFrontier[NextAnzahl] := PIdx;
            Inc(NextAnzahl);
          end;
        end;
      end;
    end;
    if Gen = AGenerationen then Break;
    SetLength(Frontier, NextAnzahl);
    for I := 0 to NextAnzahl - 1 do
      Frontier[I] := NextFrontier[I];
    FrontierAnzahl := NextAnzahl;
    if FrontierAnzahl = 0 then Break;
  end;
end;

function SammleNachfahren(const APersonen: TAHW52GedcomExportPersonen;
  const AEhen: TAHW52GedcomExportEhen;
  const AIndexe: TPersonIndexe; AProband, AGenerationen: Integer):
  TAHW52GedcomExportPersonen;
var
  Frontier, NextFrontier: array of Integer;
  FrontierAnzahl, NextAnzahl: Integer;
  Gesehen: AnsiString;
  Gen, I, J, K, PIdx, Partner, Vater, Mutter: Integer;
  Geschlecht: string;
begin
  Frontier := nil;
  NextFrontier := nil;
  Result := nil;
  if AGenerationen < 1 then AGenerationen := 1;
  I := FindePerson(AIndexe, AProband);
  if I < 0 then Exit;
  SetLength(Frontier, 8);
  Frontier[0] := I;
  FrontierAnzahl := 1;
  Gesehen := '';
  for Gen := 1 to AGenerationen do
  begin
    SetLength(NextFrontier, 8);
    NextAnzahl := 0;
    for I := 0 to FrontierAnzahl - 1 do
    begin
      if HatNummer(Gesehen, APersonen[Frontier[I]].Person.Nummer) then
        Continue;
      Gesehen := Gesehen + Zahl6(APersonen[Frontier[I]].Person.Nummer) + '*';
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := APersonen[Frontier[I]];
      if Gen = AGenerationen then Continue;
      Geschlecht := UpperCase(Trim(APersonen[Frontier[I]].Person.Geschlecht));
      for K := 0 to High(AEhen) do
      begin
        if AEhen[K].Nummer <> APersonen[Frontier[I]].Person.Nummer then
          Continue;
        Partner := AEhen[K].Epnum;
        if Partner <= 0 then Continue;
        PIdx := FindePerson(AIndexe, Partner);
        if PIdx < 0 then Continue;
        if not HatNummer(Gesehen, Partner) then
        begin
          Gesehen := Gesehen + Zahl6(Partner) + '*';
          SetLength(Result, Length(Result) + 1);
          Result[High(Result)] := APersonen[PIdx];
        end;
        if Geschlecht = 'M' then
        begin
          Vater := APersonen[Frontier[I]].Person.Nummer;
          Mutter := Partner;
        end
        else if Geschlecht = 'W' then
        begin
          Vater := Partner;
          Mutter := APersonen[Frontier[I]].Person.Nummer;
        end
        else
          Continue;
        for J := 0 to High(APersonen) do
          if (APersonen[J].Vater = Vater) and
             (APersonen[J].Mutter = Mutter) and
             not HatNummer(Gesehen, APersonen[J].Person.Nummer) then
          begin
            if NextAnzahl >= Length(NextFrontier) then
              SetLength(NextFrontier, NextAnzahl * 2 + 8);
            NextFrontier[NextAnzahl] := J;
            Inc(NextAnzahl);
          end;
      end;
    end;
    if Gen = AGenerationen then Break;
    SetLength(Frontier, NextAnzahl);
    for I := 0 to NextAnzahl - 1 do
      Frontier[I] := NextFrontier[I];
    FrontierAnzahl := NextAnzahl;
    if FrontierAnzahl = 0 then Break;
  end;
end;

procedure SchreibeAuswahlPersonen(ADatei: TGedcomDatei; AModule: TDataModule2;
  const APersonen: TAHW52GedcomExportPersonen;
  const AEhen: TAHW52GedcomExportEhen;
  const AOptionen: TAHW52GedcomExportOptionen);
var
  Indexe: TPersonIndexe;
  Auswahl: TAHW52GedcomExportPersonen;
  AuswahlNummern: AnsiString;
  PaareStrings, KinderStrings: TStringList;
  Ortsliste, QuellenListe: AnsiString;
  I, J, Lfdn, VaterLfdn, MutterLfdn, NotizMerker, NotizIndex: Integer;
  Person: TAHW52GedcomExportPerson;
  Ehe: TAHW52GedcomExportEhe;
  Eintrag, S0C, S4: AnsiString;
  PaarIndex: Integer;
  S8: AnsiString;
  Zeilen: TStringList;

  function LfdnVon(ANummer: Integer): Integer;
  var
    K: Integer;
  begin
    for K := 0 to High(Auswahl) do
      if Auswahl[K].Person.Nummer = ANummer then
        Exit(K + 1);
    Result := 0;
  end;

  procedure FuegeAuswahlFamilienHinzu;
  var
    K, C, C2: Integer;
    P: TAHW52GedcomExportPerson;
    Geschlecht: string;
    LfdnPerson, LfdnPartner: Integer;
  begin
    PaarIndex := 0;
    S8 := '';
    for K := 0 to High(Auswahl) do
    begin
      P := Auswahl[K];
      Geschlecht := UpperCase(Trim(P.Person.Geschlecht));
      LfdnPerson := K + 1;
      for C := 0 to High(AEhen) do
      begin
        if AEhen[C].Nummer <> P.Person.Nummer then Continue;
        if AEhen[C].Epnum <= 0 then Continue;
        if not HatNummer(AuswahlNummern, AEhen[C].Epnum) then Continue;
        if not GedcomPaarNeu(S8, P.Person.Nummer, AEhen[C].Epnum) then
          Continue;
        LfdnPartner := LfdnVon(AEhen[C].Epnum);
        if LfdnPartner = 0 then Continue;
        if Geschlecht = 'M' then
          S0C := Zahl6(LfdnPerson) + Zahl6(LfdnPartner)
        else
          S0C := Zahl6(LfdnPartner) + Zahl6(LfdnPerson);
        S4 := '';
        for C2 := 0 to High(Auswahl) do
        begin
          if not HatNummer(AuswahlNummern, Auswahl[C2].Person.Nummer) then
            Continue;
          if Geschlecht = 'M' then
          begin
            if (Auswahl[C2].Vater <> P.Person.Nummer) or
               (Auswahl[C2].Mutter <> AEhen[C].Epnum) then Continue;
          end
          else
          begin
            if (Auswahl[C2].Mutter <> P.Person.Nummer) or
               (Auswahl[C2].Vater <> AEhen[C].Epnum) then Continue;
          end;
          S4 := S4 + '*' + Zahl6(LfdnVon(Auswahl[C2].Person.Nummer));
        end;
        Inc(PaarIndex);
        S0C := S0C + S4 + Zahl6(PaarIndex);
        PaareStrings.Add(string(S0C));
        KinderStrings.Add(string(S4 + Zahl6(PaarIndex)));
      end;
      S4 := '';
      if Geschlecht = 'M' then
      begin
        for C2 := 0 to High(Auswahl) do
          if (Auswahl[C2].Vater = P.Person.Nummer) and
             (Auswahl[C2].Mutter = 0) and
             HatNummer(AuswahlNummern, Auswahl[C2].Person.Nummer) then
            S4 := S4 + '*' + Zahl6(LfdnVon(Auswahl[C2].Person.Nummer));
        if S4 <> '' then
        begin
          Inc(PaarIndex);
          PaareStrings.Add(string(Zahl6(LfdnPerson) + '000000' + S4 +
            Zahl6(PaarIndex)));
          KinderStrings.Add(string(S4 + Zahl6(PaarIndex)));
        end;
      end
      else if Geschlecht = 'W' then
      begin
        for C2 := 0 to High(Auswahl) do
          if (Auswahl[C2].Mutter = P.Person.Nummer) and
             (Auswahl[C2].Vater = 0) and
             HatNummer(AuswahlNummern, Auswahl[C2].Person.Nummer) then
            S4 := S4 + '*' + Zahl6(LfdnVon(Auswahl[C2].Person.Nummer));
        if S4 <> '' then
        begin
          Inc(PaarIndex);
          PaareStrings.Add(string('000000' + Zahl6(LfdnPerson) + S4 +
            Zahl6(PaarIndex)));
          KinderStrings.Add(string(S4 + Zahl6(PaarIndex)));
        end;
      end;
    end;
  end;

begin
  Indexe := PersonenIndexBauen(APersonen);
  case AOptionen.Umfang of
    gguVorfahren: Auswahl := SammleVorfahren(APersonen, Indexe,
      AOptionen.Proband, AOptionen.Generationen);
    gguNachfahren: Auswahl := SammleNachfahren(APersonen, AEhen, Indexe,
      AOptionen.Proband, AOptionen.Generationen);
  else
    Auswahl := nil;
  end;
  if Length(Auswahl) = 0 then
    raise Exception.Create('Keine Personen fuer den GEDCOM-Export gefunden.');
  AuswahlNummern := '';
  for I := 0 to High(Auswahl) do
    AuswahlNummern := AuswahlNummern + Zahl6(Auswahl[I].Person.Nummer) + '*';
  PaareStrings := TStringList.Create;
  KinderStrings := TStringList.Create;
  Zeilen := TStringList.Create;
  try
    FuegeAuswahlFamilienHinzu;
    Ortsliste := '';
    QuellenListe := '';
    for I := 0 to High(Auswahl) do
    begin
      Person := Auswahl[I];
      Lfdn := I + 1;
      NotizMerker := 0;
      SchreibeGedcomPersonKennung(ADatei, Lfdn);
      SchreibeGedcomPersonFelder(ADatei, Person.Person, AOptionen.Utf8, True);
      if Trim(Person.Person.Quelle) <> '' then
        SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
          Person.Person.Quelle, True, @QuellenListe);
      if SchreibeGedcomPersonEreigniskopf(ADatei, Person.Geburt) then
      begin
        SchreibeGedcomEreignisOrtMitVerweis(AModule, ADatei, Person.Geburt.Ort,
          Ortsliste, AOptionen.Utf8);
        SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
          Person.Person.Geburtsquelle, False, @QuellenListe);
      end;
      if SchreibeGedcomPersonEreigniskopf(ADatei, Person.Taufe) then
      begin
        SchreibeGedcomEreignisOrtMitVerweis(AModule, ADatei, Person.Taufe.Ort,
          Ortsliste, AOptionen.Utf8);
        SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
          Person.Person.Taufquelle, False, @QuellenListe);
      end;
      SchreibeGedcomTaufpaten(ADatei, Person.Person, AOptionen.Utf8);
      if SchreibeGedcomPersonEreigniskopf(ADatei, Person.Tod) then
      begin
        SchreibeGedcomEreignisOrtMitVerweis(AModule, ADatei, Person.Tod.Ort,
          Ortsliste, AOptionen.Utf8);
        SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
          Person.Person.Sterbequelle, False, @QuellenListe);
      end;
      SchreibeGedcomTodesursache(ADatei, Person.Person, AOptionen.Utf8);
      if SchreibeGedcomPersonEreigniskopf(ADatei, Person.Bestattung) then
      begin
        SchreibeGedcomEreignisOrtMitVerweis(AModule, ADatei,
          Person.Bestattung.Ort, Ortsliste, AOptionen.Utf8);
        SchreibeGefundenenGedcomQuellenverweis(AModule, ADatei,
          Person.Person.Bestattungsquelle, False, @QuellenListe);
      end;
      SchreibeGedcomWohnsitz(ADatei, Person.Person, AOptionen.Utf8, True);
      SchreibeGedcomPersonZusatzNotizen(ADatei, Person.Person, NotizMerker,
        AOptionen.Utf8, True);
      if (not AOptionen.TexteAusschliessen) and (Person.Kommentar <> '') then
      begin
        Zeilen.Clear;
        Zeilen.Text := Person.Kommentar;
        NotizIndex := 0;
        SchreibeGedcomKommentar(ADatei, Zeilen, NotizMerker, NotizIndex,
          AOptionen.Utf8, True);
      end;
      if (PaareStrings.Count > 0) or (KinderStrings.Count > 0) then
        SchreibeGedcomVorfahrenFamilienverweise(ADatei, PaareStrings,
          KinderStrings, Lfdn);
    end;
    for I := 0 to PaareStrings.Count - 1 do
    begin
      Eintrag := AnsiString(PaareStrings[I]);
      SchreibeGedcomVorfahrenFamilienkopf(ADatei, Eintrag);
      if (Copy(Eintrag, 1, 6) <> '000000') and
         (Copy(Eintrag, 7, 6) <> '000000') then
      begin
        VaterLfdn := StrToInt(Copy(Eintrag, 1, 6));
        MutterLfdn := StrToInt(Copy(Eintrag, 7, 6));
        if (VaterLfdn >= 1) and (VaterLfdn <= Length(Auswahl)) and
           (MutterLfdn >= 1) and (MutterLfdn <= Length(Auswahl)) then
        begin
          for J := 0 to High(AEhen) do
          begin
            Ehe := AEhen[J];
            if (Ehe.Nummer = Auswahl[VaterLfdn - 1].Person.Nummer) and
               (Ehe.Epnum = Auswahl[MutterLfdn - 1].Person.Nummer) then
            begin
              SchreibeGedcomVorfahrenEhe(AModule, ADatei, Ehe.Ehe, Eintrag,
                Ortsliste, QuellenListe, AOptionen.Utf8);
              Break;
            end;
          end;
        end;
      end;
    end;
    SchreibeOrtsListe(ADatei, AModule, Ortsliste, AOptionen.Utf8, True);
    SchreibeQuellenListe(ADatei, AModule, QuellenListe, AOptionen.Utf8, True);
  finally
    Zeilen.Free;
    KinderStrings.Free;
    PaareStrings.Free;
  end;
end;

function SchreibeKonfigurierteGedcomDatei(AModule: TDataModule2;
  const ADatei: string; const AOptionen: TAHW52GedcomExportOptionen;
  out AFehler: string): Boolean;
var
  Personen: TAHW52GedcomExportPersonen;
  Ehen: TAHW52GedcomExportEhen;
  Orte: TAHW52GedcomExportOrte;
  Quellen: TAHW52GedcomExportQuellen;
  Adoptionen: TAHW52GedcomExportAdoptionen;
  Stream: TGedcomStreamDatei;
  AnsiFlag, Utf8Flag, WeiteresFlag: Integer;
  DateiAngelegt: Boolean;
begin
  Result := False;
  AFehler := '';
  DateiAngelegt := False;
  AnsiFlag := 0;
  Utf8Flag := 0;
  WeiteresFlag := 0;
  if Trim(ADatei) = '' then
  begin
    AFehler := 'Kein Dateiname angegeben.';
    Exit;
  end;
  if AModule = nil then
  begin
    AFehler := 'Kein Datenmodul verfuegbar.';
    Exit;
  end;
  try
    if not AModule.ReadConfiguredGedcomDaten(Personen, Ehen, Orte, Quellen,
      Adoptionen) then
    begin
      AFehler := 'Es ist kein Mandant geoeffnet.';
      Exit;
    end;
    if Length(Personen) = 0 then
    begin
      AFehler := 'Keine Personen vorhanden.';
      Exit;
    end;
    Stream := TGedcomStreamDatei.CreateDatei(ADatei);
    DateiAngelegt := True;
    try
      SchreibeGedcomKopf(Stream, AnsiString(ExtractFileName(ADatei)),
        not AOptionen.Utf8, AOptionen.Utf8, False, AnsiFlag, Utf8Flag,
        WeiteresFlag);
      SchreibeGedcomAbsender(Stream, AOptionen.Absender, AOptionen.Utf8);
      case AOptionen.Umfang of
        gguAlle:
          SchreibeAllePersonen(Stream, AModule, Personen, Ehen, Adoptionen,
            AOptionen);
        gguVorfahren, gguNachfahren:
          SchreibeAuswahlPersonen(Stream, AModule, Personen, Ehen,
            AOptionen);
      end;
      Stream.SchreibeZeile('0 TRLR');
      Stream.Schliesse;
      Result := True;
    finally
      Stream.Free;
    end;
  except
    on E: Exception do
    begin
      if DateiAngelegt and FileExists(ADatei) then
        DeleteFile(ADatei);
      AFehler := E.Message;
      Result := False;
    end;
  end;
end;

end.
