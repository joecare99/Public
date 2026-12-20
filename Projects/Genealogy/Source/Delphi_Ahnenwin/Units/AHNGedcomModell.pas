unit AHNGedcomModell;

interface

uses SysUtils, Classes, Contnrs, AHNGedcomBaum;

function IstEreignis(const ATag: string): Boolean;
function EreignisZielfeld(const ATag: string): string;

type
  TGedcomEreignis = class;

  TGedcomQuelle = class
  public
    Knoten: TGedcomKnoten;
    Kontext, Typ, Wert, Titel, Seite: string;
    Aufgeloest: Boolean;
    Ereignis: TGedcomEreignis;
    Anzeige: string;
  end;

  TGedcomOrtsname = class
  public
    Wert, Sprache, Typ: string;
  end;

  TGedcomOrt = class
  private
    FOrtsnamen: TObjectList;
  public
    Name, Original, Kennung, PLZ, Gov, Breite, Laenge, Maid,
      Kreis, Bundesland, Staat, Regierungsbezirk: string;
    ReferenzFehlt: Boolean;
    constructor Create;
    destructor Destroy; override;
    property Ortsnamen: TObjectList read FOrtsnamen;
  end;

  TGedcomEreignis = class
  public
    Knoten: TGedcomKnoten;
    Tag, Typ, Datum, Ort, Quelle, Familie, AdoptivEltern: string;
    Beschreibung, Religion, OrtHinweis, Adresse: string;
    Ortsdaten: TGedcomOrt;
    Notizen, Todesursachen: TObjectList;
    constructor Create;
    destructor Destroy; override;
  end;

  TGedcomFakt = class
  public
    Knoten: TGedcomKnoten;
    Tag, Wert, Unterstruktur, AenderungsDatum, AenderungsZeit: string;
  end;

  TGedcomNotiz = class
  public
    Knoten: TGedcomKnoten;
    Kontext, Text: string;
    ReferenzFehlt: Boolean;
  end;

  TGedcomFamilienbezug = class
  public
    Knoten: TGedcomKnoten;
    Kennung, Beziehung: string;
  end;

  TGedcomPerson = class
  private
    FEreignisse, FFakten, FNotizen, FKinderFamilien, FPartnerFamilien,
      FQuellen, FRufnamen, FSpitznamen: TObjectList;
    FAlternativeNamen, FOffeneAlias: TStringList;
  public
    Knoten: TGedcomKnoten;
    Kennung, Name, Vornamen, Geschlecht: string;
    constructor Create;
    destructor Destroy; override;
    property Ereignisse: TObjectList read FEreignisse;
    property Fakten: TObjectList read FFakten;
    property Notizen: TObjectList read FNotizen;
    property KinderFamilien: TObjectList read FKinderFamilien;
    property PartnerFamilien: TObjectList read FPartnerFamilien;
    property Quellen: TObjectList read FQuellen;
    property Rufnamen: TObjectList read FRufnamen;
    property Spitznamen: TObjectList read FSpitznamen;
    property AlternativeNamen: TStringList read FAlternativeNamen;
    property OffeneAlias: TStringList read FOffeneAlias;
  end;

  TGedcomFamilie = class
  private
    FEreignisse, FFakten, FNotizen, FQuellen: TObjectList;
    FKinder: TStringList;
  public
    Knoten: TGedcomKnoten;
    Kennung, Mann, Frau: string;
    constructor Create;
    destructor Destroy; override;
    property Ereignisse: TObjectList read FEreignisse;
    property Fakten: TObjectList read FFakten;
    property Notizen: TObjectList read FNotizen;
    property Kinder: TStringList read FKinder;
    property Quellen: TObjectList read FQuellen;
  end;

  TGedcomModell = class
  private
    FPersonen, FFamilien: TObjectList;
    FDokument: TGedcomDokument;
    FOrtFormat: string;
    procedure LeseEreignisseUndFakten(AQuelle: TGedcomKnoten;
      AEreignisse, AFakten: TObjectList);
    procedure LeseNotizen(AQuelle: TGedcomKnoten; ANotizen: TObjectList;
      const AKontext: string);
    procedure LeseQuellen(AKnoten: TGedcomKnoten; AQuellen: TObjectList;
      const AKontext, ATyp: string; AEreignisse: TObjectList;
      AEreignis: TGedcomEreignis);
    function LeseOrt(AKnoten: TGedcomKnoten): TGedcomOrt;
    procedure LesePerson(AKnoten: TGedcomKnoten);
    procedure LeseFamilie(AKnoten: TGedcomKnoten);
  public
    constructor Create(ADokument: TGedcomDokument);
    destructor Destroy; override;
    function Person(const AKennung: string): TGedcomPerson;
    function Familie(const AKennung: string): TGedcomFamilie;
    property Personen: TObjectList read FPersonen;
    property Familien: TObjectList read FFamilien;
  end;

implementation

constructor TGedcomEreignis.Create;
begin
  inherited Create;
  Notizen := TObjectList.Create(True);
  Todesursachen := TObjectList.Create(True);
end;

destructor TGedcomEreignis.Destroy;
begin
  Todesursachen.Free;
  Notizen.Free;
  Ortsdaten.Free;
  inherited Destroy;
end;

constructor TGedcomOrt.Create;
begin
  inherited Create;
  FOrtsnamen := TObjectList.Create(True);
end;

destructor TGedcomOrt.Destroy;
begin
  FOrtsnamen.Free;
  inherited Destroy;
end;

function TextMitFortsetzung(AKnoten: TGedcomKnoten): string;
var
  I: Integer;
  K: TGedcomKnoten;
begin
  Result := AKnoten.Wert;
  for I := 0 to AKnoten.KindAnzahl - 1 do
  begin
    K := AKnoten.Kindelemente[I];
    if SameText(K.Tag, 'CONC') then
      Result := Result + K.Wert
    else if SameText(K.Tag, 'CONT') then
      Result := Result + #13#10 + K.Wert;
  end;
end;

procedure TextfaktenLesen(AQuelle: TGedcomKnoten; const ATag: string;
  AZiel: TObjectList);
var
  I: Integer;
  K: TGedcomKnoten;
  Fakt: TGedcomFakt;
begin
  if AQuelle = nil then Exit;
  for I := 0 to AQuelle.KindAnzahl - 1 do
  begin
    K := AQuelle.Kindelemente[I];
    if not SameText(K.Tag, ATag) then Continue;
    Fakt := TGedcomFakt.Create;
    Fakt.Knoten := K;
    Fakt.Tag := K.Tag;
    Fakt.Wert := TextMitFortsetzung(K);
    AZiel.Add(Fakt);
  end;
end;

function AdresseAlsText(AKnoten: TGedcomKnoten): string;
var
  Teile: TStringList;
  I: Integer;
  Ort: string;
  procedure Hinzufuegen(const AWert: string);
  var
    Zeilen: TStringList;
    J: Integer;
    S: string;
  begin
    Zeilen := TStringList.Create;
    try
      Zeilen.Text := AWert;
      for J := 0 to Zeilen.Count - 1 do
      begin
        S := Trim(Zeilen[J]);
        if (S <> '') and (Teile.IndexOf(S) < 0) then Teile.Add(S);
      end;
    finally
      Zeilen.Free;
    end;
  end;
  function Adressfeld(const ATag: string): string;
  var K: TGedcomKnoten;
  begin
    K := AKnoten.Kind(ATag);
    if K = nil then Result := '' else Result := TextMitFortsetzung(K);
  end;
begin
  Teile := TStringList.Create;
  try
    Hinzufuegen(TextMitFortsetzung(AKnoten));
    Hinzufuegen(Adressfeld('ADR1'));
    Hinzufuegen(Adressfeld('ADR2'));
    Hinzufuegen(Adressfeld('ADR3'));
    Ort := Trim(Adressfeld('POST') + ' ' + Adressfeld('CITY'));
    Hinzufuegen(Ort);
    Hinzufuegen(Adressfeld('STAE'));
    Hinzufuegen(Adressfeld('CTRY'));
    Result := '';
    for I := 0 to Teile.Count - 1 do
    begin
      if Result <> '' then Result := Result + ', ';
      Result := Result + Teile[I];
    end;
  finally
    Teile.Free;
  end;
end;

function FaktUnterstruktur(AKnoten: TGedcomKnoten; ATiefe: Integer): string;
var
  I: Integer;
  K: TGedcomKnoten;
  Wert: string;
begin
  Result := '';
  for I := 0 to AKnoten.KindAnzahl - 1 do
  begin
    K := AKnoten.Kindelemente[I];
    if SameText(K.Tag, 'CONT') or SameText(K.Tag, 'CONC') then Continue;
    Wert := TextMitFortsetzung(K);
    if (Length(K.Wert) > 2) and (K.Wert[1] = '@') and
      (K.Wert[Length(K.Wert)] = '@') then
      Wert := Copy(Wert, Length(K.Wert) + 1, MaxInt);
    Result := Result + #13#10 + StringOfChar(' ', ATiefe * 2) + K.Tag + ': ' +
      Wert + FaktUnterstruktur(K, ATiefe + 1);
  end;
end;

procedure NamensfaktenLesen(AName: TGedcomKnoten; AFakten: TObjectList);
var
  I: Integer;
  K: TGedcomKnoten;
  Fakt: TGedcomFakt;
begin
  for I := 0 to AName.KindAnzahl - 1 do
  begin
    K := AName.Kindelemente[I];
    if not (SameText(K.Tag, 'NPFX') or SameText(K.Tag, 'SPFX') or
      SameText(K.Tag, 'NSFX')) then Continue;
    Fakt := TGedcomFakt.Create;
    Fakt.Knoten := K;
    Fakt.Tag := 'NAME/' + UpperCase(K.Tag);
    Fakt.Wert := TextMitFortsetzung(K);
    Fakt.Unterstruktur := #13#10 + '  NAME: ' + AName.Wert +
      FaktUnterstruktur(K, 1);
    AFakten.Add(Fakt);
  end;
end;

function IstEreignis(const ATag: string): Boolean;
begin
  Result := (ATag = 'BIRT') or (ATag = 'CHR') or (ATag = 'BAPM') or
    (ATag = 'BAP') or (ATag = 'DEAT') or (ATag = 'BURI') or
    (ATag = 'CREM') or (ATag = 'ADOP') or (ATag = 'CONF') or (ATag = 'RESI') or
    (ATag = 'BARM') or (ATag = 'BASM') or (ATag = 'BLES') or
    (ATag = 'CENS') or (ATag = 'CHRA') or (ATag = 'FCOM') or
    (ATag = 'NATU') or (ATag = 'NATI') or (ATag = 'ORDN') or
    (ATag = 'PROB') or (ATag = 'WILL') or
    (ATag = 'EMIG') or (ATag = 'IMMI') or (ATag = 'GRAD') or
    (ATag = 'EDUC') or (ATag = 'OCCU') or (ATag = 'RETI') or
    (ATag = 'ENGA') or (ATag = 'MARR') or (ATag = 'DIV') or
    (ATag = 'DIVF') or (ATag = 'EVEN') or (ATag = 'FACT') or
    (ATag = 'DSCR');
end;

function EreignisZielfeld(const ATag: string): string;
begin
  if SameText(ATag, 'BIRT') then Result := 'GEBURT'
  else if SameText(ATag, 'BAPM') or SameText(ATag, 'BAP') or
    SameText(ATag, 'CHR') then Result := 'TAUFE'
  else if SameText(ATag, 'DEAT') then Result := 'TOD'
  else if SameText(ATag, 'BURI') or SameText(ATag, 'CREM') then
    Result := 'BESTATTUNG'
  else if SameText(ATag, 'RESI') then Result := 'WOHNORT'
  else if SameText(ATag, 'OCCU') then Result := 'BERUF'
  else Result := 'TAG:' + UpperCase(ATag);
end;

constructor TGedcomPerson.Create;
begin
  inherited Create;
  FEreignisse := TObjectList.Create(True);
  FFakten := TObjectList.Create(True);
  FNotizen := TObjectList.Create(True);
  FKinderFamilien := TObjectList.Create(True);
  FPartnerFamilien := TObjectList.Create(True);
  FQuellen := TObjectList.Create(True);
  FRufnamen := TObjectList.Create(True);
  FSpitznamen := TObjectList.Create(True);
  FAlternativeNamen := TStringList.Create;
  FOffeneAlias := TStringList.Create;
end;

destructor TGedcomPerson.Destroy;
begin
  FSpitznamen.Free;
  FRufnamen.Free;
  FOffeneAlias.Free;
  FAlternativeNamen.Free;
  FQuellen.Free;
  FPartnerFamilien.Free;
  FKinderFamilien.Free;
  FNotizen.Free;
  FFakten.Free;
  FEreignisse.Free;
  inherited Destroy;
end;

constructor TGedcomFamilie.Create;
begin
  inherited Create;
  FEreignisse := TObjectList.Create(True);
  FFakten := TObjectList.Create(True);
  FNotizen := TObjectList.Create(True);
  FQuellen := TObjectList.Create(True);
  FKinder := TStringList.Create;
  FKinder.Sorted := False;
end;

destructor TGedcomFamilie.Destroy;
begin
  FQuellen.Free;
  FKinder.Free;
  FNotizen.Free;
  FFakten.Free;
  FEreignisse.Free;
  inherited Destroy;
end;

constructor TGedcomModell.Create(ADokument: TGedcomDokument);
var
  I: Integer;
  Objekte: TObjectList;
begin
  inherited Create;
  FDokument := ADokument;
  FPersonen := TObjectList.Create(True);
  FFamilien := TObjectList.Create(True);
  Objekte := ADokument.Objekte('INDI');
  with ADokument.Objekte('HEAD') do
  try
    if (Count > 0) and (TGedcomKnoten(Items[0]).Kind('PLAC') <> nil) then
      FOrtFormat := TGedcomKnoten(Items[0]).Kind('PLAC').WertVon('FORM');
  finally
    Free;
  end;
  try
    for I := 0 to Objekte.Count - 1 do
      LesePerson(TGedcomKnoten(Objekte[I]));
  finally
    Objekte.Free;
  end;
  Objekte := ADokument.Objekte('FAM');
  try
    for I := 0 to Objekte.Count - 1 do
      LeseFamilie(TGedcomKnoten(Objekte[I]));
  finally
    Objekte.Free;
  end;
end;

destructor TGedcomModell.Destroy;
begin
  FFamilien.Free;
  FPersonen.Free;
  inherited Destroy;
end;

procedure TGedcomModell.LeseEreignisseUndFakten(AQuelle: TGedcomKnoten;
  AEreignisse, AFakten: TObjectList);
var
  I: Integer;
  Kind, Unter, Ziel: TGedcomKnoten;
  Ereignis: TGedcomEreignis;
  Fakt: TGedcomFakt;
begin
  for I := 0 to AQuelle.KindAnzahl - 1 do
  begin
    Kind := AQuelle.Kindelemente[I];
    if IstEreignis(UpperCase(Kind.Tag)) then
    begin
      Ereignis := TGedcomEreignis.Create;
      Ereignis.Knoten := Kind;
      Ereignis.Tag := Kind.Tag;
      Ereignis.Typ := Kind.WertVon('TYPE');
      Ereignis.Datum := Kind.WertVon('DATE');
      Ereignis.Religion := Kind.WertVon('RELI');
      Ereignis.Ort := Kind.WertVon('PLAC');
      if SameText(Kind.Tag, 'RESI') and (Kind.Kind('ADDR') <> nil) then
        Ereignis.Adresse := AdresseAlsText(Kind.Kind('ADDR'));
      if Kind.Kind('PLAC') <> nil then
        Ereignis.Ortsdaten := LeseOrt(Kind.Kind('PLAC'));
      Ereignis.Quelle := Kind.WertVon('SOUR');
      Unter := Kind.Kind('FAMC');
      if Unter <> nil then
      begin
        Ereignis.Familie := Unter.Wert;
        Ereignis.AdoptivEltern := Unter.WertVon('ADOP');
      end;
      Ereignis.Beschreibung := Kind.Wert;
      if SameText(Kind.Tag, 'DEAT') and SameText(AQuelle.Tag, 'INDI') then
        TextfaktenLesen(Kind, 'CAUS', Ereignis.Todesursachen);
      AEreignisse.Add(Ereignis);
      LeseNotizen(Kind, Ereignis.Notizen, '');
    end
    else if (UpperCase(Kind.Tag) <> 'NAME') and
      (UpperCase(Kind.Tag) <> 'SEX') and
      (UpperCase(Kind.Tag) <> 'FAMC') and
      (UpperCase(Kind.Tag) <> 'FAMS') and
      (UpperCase(Kind.Tag) <> 'HUSB') and
      (UpperCase(Kind.Tag) <> 'WIFE') and
      (UpperCase(Kind.Tag) <> 'CHIL') and
      (UpperCase(Kind.Tag) <> 'ALIA') and
      (UpperCase(Kind.Tag) <> 'AKA') and
      (UpperCase(Kind.Tag) <> '_RUFNAME') and
      (UpperCase(Kind.Tag) <> 'SOUR') and
      (UpperCase(Kind.Tag) <> 'NOTE') then
    begin
      Fakt := TGedcomFakt.Create;
      Fakt.Knoten := Kind;
      Fakt.Tag := Kind.Tag;
      Fakt.Wert := Kind.Wert;
      if SameText(Kind.Tag, 'ADDR') and
        (SameText(AQuelle.Tag, 'FAM') or SameText(AQuelle.Tag, 'INDI')) then
        Fakt.Wert := AdresseAlsText(Kind);
      if SameText(Kind.Tag, 'UID') or SameText(Kind.Tag, '_UID') or
        SameText(Kind.Tag, 'CHAN') or SameText(Kind.Tag, 'TITL') or
        SameText(Kind.Tag, 'PROP') or SameText(Kind.Tag, 'REFN') or
        SameText(Kind.Tag, 'RELI') or SameText(Kind.Tag, 'NCHI') or
        SameText(Kind.Tag, 'NMR') then
      begin
        Fakt.Wert := TextMitFortsetzung(Kind);
        Fakt.Unterstruktur := FaktUnterstruktur(Kind, 1);
        if SameText(Kind.Tag, 'CHAN') then
        begin
          Unter := Kind.Kind('DATE');
          if Unter <> nil then
          begin
            Fakt.AenderungsDatum := TextMitFortsetzung(Unter);
            Fakt.AenderungsZeit := Unter.WertVon('TIME');
          end;
          if Fakt.AenderungsZeit = '' then
            Fakt.AenderungsZeit := Kind.WertVon('TIME');
        end;
      end;
      if SameText(Kind.Tag, 'ASSO') and SameText(AQuelle.Tag, 'INDI') then
      begin
        if (Length(Kind.Wert) > 2) and (Kind.Wert[1] = '@') and
          (Kind.Wert[Length(Kind.Wert)] = '@') then
        begin
          Fakt.Wert := '';
          Ziel := FDokument.Objekt(Kind.Wert);
          if (Ziel <> nil) and SameText(Ziel.Tag, 'INDI') then
          begin
            Unter := Ziel.Kind('NAME');
            if Unter <> nil then
            begin
              Fakt.Wert := Trim(StringReplace(Unter.Wert, '/', '', [rfReplaceAll]));
              if Fakt.Wert = '' then
                Fakt.Wert := Trim(Unter.WertVon('GIVN') + ' ' +
                  Unter.WertVon('SURN'));
            end;
          end;
        end;
        Fakt.Unterstruktur := FaktUnterstruktur(Kind, 1);
      end;
      AFakten.Add(Fakt);
    end;
  end;
end;

procedure TGedcomModell.LeseQuellen(AKnoten: TGedcomKnoten;
  AQuellen: TObjectList; const AKontext, ATyp: string;
  AEreignisse: TObjectList; AEreignis: TGedcomEreignis);
var
  I, J, EreignisIndex: Integer;
  K, Ziel, Titel, Seite: TGedcomKnoten;
  Q: TGedcomQuelle;
  Kontext, Typ: string;
  Ereignis: TGedcomEreignis;
begin
  EreignisIndex := 0;
  for I := 0 to AKnoten.KindAnzahl - 1 do
  begin
    K := AKnoten.Kindelemente[I];
    if SameText(K.Tag, 'SOUR') then
    begin
      Q := TGedcomQuelle.Create;
      Q.Knoten := K;
      AQuellen.Add(Q);
      Q.Kontext := AKontext;
      Q.Typ := ATyp;
      if (AEreignis <> nil) and SameText(AKontext, AEreignis.Tag) then
        Q.Ereignis := AEreignis;
      Q.Wert := K.Wert;
      for J := 0 to K.KindAnzahl - 1 do
      begin
        Seite := K.Kindelemente[J];
        if SameText(Seite.Tag, 'PAGE') then
        begin
          if Q.Seite <> '' then Q.Seite := Q.Seite + #13#10;
          Q.Seite := Q.Seite + TextMitFortsetzung(Seite);
        end;
      end;
      if (Length(Q.Wert) > 1) and (Q.Wert[1] = '@') and
        (Q.Wert[Length(Q.Wert)] = '@') then
      begin
        Ziel := FDokument.Objekt(Q.Wert);
        if (Ziel <> nil) and SameText(Ziel.Tag, 'SOUR') then
        begin
          Titel := Ziel.Kind('TITL');
          if Titel <> nil then Q.Titel := TextMitFortsetzung(Titel);
        end;
      end
      else
        Q.Titel := TextMitFortsetzung(K);
      Q.Aufgeloest := Trim(Q.Titel) <> '';
    end
    else if not SameText(K.Tag, 'NOTE') and not SameText(K.Tag, 'CONT') and
      not SameText(K.Tag, 'CONC') then
    begin
      Kontext := AKontext;
      if Kontext <> '' then Kontext := Kontext + '/';
      Kontext := Kontext + UpperCase(K.Tag);
      Typ := ATyp;
      if AKontext = '' then Typ := K.WertVon('TYPE');
      Ereignis := AEreignis;
      if (AKontext = '') and IstEreignis(UpperCase(K.Tag)) then
      begin
        Ereignis := nil;
        if EreignisIndex < AEreignisse.Count then
          Ereignis := TGedcomEreignis(AEreignisse[EreignisIndex]);
        Inc(EreignisIndex);
      end;
      LeseQuellen(K, AQuellen, Kontext, Typ, AEreignisse, Ereignis);
    end;
  end;
end;

function TGedcomModell.LeseOrt(AKnoten: TGedcomKnoten): TGedcomOrt;
var
  Ziel, Map: TGedcomKnoten;
  BesuchteOrte: TStringList;
  P, I: Integer;
  FormatText, Rest, Teil: string;
  Namen, Werte: TStringList;

  procedure OrtsnamenLesen(AOrt: TGedcomKnoten);
  var
    J: Integer;
    Knoten, Verweis: TGedcomKnoten;
    Ortsname: TGedcomOrtsname;
  begin
    if AOrt = nil then Exit;
    if (AOrt.Kennung <> '') then
    begin
      if BesuchteOrte.IndexOf(AOrt.Kennung) >= 0 then Exit;
      BesuchteOrte.Add(AOrt.Kennung);
    end;
    for J := 0 to AOrt.KindAnzahl - 1 do
    begin
      Knoten := AOrt.Kindelemente[J];
      if SameText(Knoten.Tag, 'NAME') then
      begin
        Ortsname := TGedcomOrtsname.Create;
        Ortsname.Wert := TextMitFortsetzung(Knoten);
        Ortsname.Sprache := Knoten.WertVon('LANG');
        Ortsname.Typ := AOrt.WertVon('TYPE');
        if Ortsname.Wert <> '' then Result.Ortsnamen.Add(Ortsname)
        else Ortsname.Free;
      end
      else if SameText(Knoten.Tag, '_LOC') then
      begin
        Verweis := FDokument.Objekt(Knoten.Wert);
        if (Verweis <> nil) and SameText(Verweis.Tag, '_LOC') then
          OrtsnamenLesen(Verweis)
        else
          Result.ReferenzFehlt := True;
      end;
    end;
  end;

  procedure Zerlege(const AText: string; AListe: TStrings);
  var
    S: string;
    Trennung: Integer;
  begin
    S := AText;
    repeat
      Trennung := Pos(',', S);
      if Trennung = 0 then
      begin
        AListe.Add(Trim(S));
        Break;
      end;
      AListe.Add(Trim(Copy(S, 1, Trennung - 1)));
      Delete(S, 1, Trennung);
    until False;
  end;
begin
  Result := TGedcomOrt.Create;
  BesuchteOrte := TStringList.Create;
  try
  Result.Original := AKnoten.Wert;
  Result.Name := Trim(AKnoten.Wert);
  P := Pos(',', Result.Name);
  if P > 0 then Result.Name := Trim(Copy(Result.Name, 1, P - 1));
  FormatText := AKnoten.WertVon('FORM');
  if FormatText = '' then FormatText := FOrtFormat;
  if FormatText <> '' then
  begin
    Namen := TStringList.Create;
    Werte := TStringList.Create;
    try
      Zerlege(FormatText, Namen);
      Zerlege(AKnoten.Wert, Werte);
      if Namen.Count = Werte.Count then
        for I := 1 to Namen.Count - 1 do
        begin
          Teil := Trim(Namen[I]);
          Rest := Werte[I];
          if SameText(Teil, 'Kreis') or SameText(Teil, 'Landkreis') then
            Result.Kreis := Rest
          else if SameText(Teil, 'Bundesland') or SameText(Teil, 'Reichsgau') then
            Result.Bundesland := Rest
          else if SameText(Teil, 'Staat') then Result.Staat := Rest
          else if SameText(Teil, 'Regierungsbezirk') then
            Result.Regierungsbezirk := Rest;
        end;
    finally
      Werte.Free;
      Namen.Free;
    end;
  end;
  Result.Kennung := AKnoten.WertVon('_LOC');
  Ziel := nil;
  if Result.Kennung <> '' then Ziel := FDokument.Objekt(Result.Kennung);
  if (Ziel <> nil) and SameText(Ziel.Tag, '_LOC') then
  begin
    OrtsnamenLesen(Ziel);
    if Result.Name = '' then Result.Name := Ziel.WertVon('NAME');
    Result.PLZ := Ziel.WertVon('_POST');
    Result.Gov := Ziel.WertVon('_GOV');
    Result.Maid := Ziel.WertVon('_MAIDENHEAD');
    Map := Ziel.Kind('MAP');
    if Map <> nil then
    begin
      Result.Breite := Map.WertVon('LATI');
      Result.Laenge := Map.WertVon('LONG');
    end;
  end
  else if Result.Kennung <> '' then
  begin
    Result.ReferenzFehlt := True;
  end;
  if AKnoten.WertVon('_GOV') <> '' then
    Result.Gov := AKnoten.WertVon('_GOV');
  Map := AKnoten.Kind('MAP');
  if Map <> nil then
  begin
    if Map.WertVon('LATI') <> '' then Result.Breite := Map.WertVon('LATI');
    if Map.WertVon('LONG') <> '' then Result.Laenge := Map.WertVon('LONG');
  end;
  finally
    BesuchteOrte.Free;
  end;
end;

procedure TGedcomModell.LeseNotizen(AQuelle: TGedcomKnoten;
  ANotizen: TObjectList; const AKontext: string);
var
  I: Integer;
  K, Ziel: TGedcomKnoten;
  Notiz: TGedcomNotiz;
  Kontext, Wert: string;
begin
  for I := 0 to AQuelle.KindAnzahl - 1 do
  begin
    K := AQuelle.Kindelemente[I];
    if SameText(K.Tag, 'NOTE') then
    begin
      Notiz := TGedcomNotiz.Create;
      Notiz.Knoten := K;
      ANotizen.Add(Notiz);
      Notiz.Kontext := AKontext;
      Wert := K.Wert;
      if (Length(Wert) > 2) and (Wert[1] = '@') and
        (Wert[Length(Wert)] = '@') and (Pos('@', Copy(Wert, 2, Length(Wert) - 2)) = 0) then
      begin
        Ziel := FDokument.Objekt(Wert);
        Notiz.ReferenzFehlt := (Ziel = nil);
        if not Notiz.ReferenzFehlt then
          Notiz.ReferenzFehlt := not SameText(Ziel.Tag, 'NOTE');
        if Notiz.ReferenzFehlt then
          Notiz.Text := Copy(TextMitFortsetzung(K), Length(Wert) + 1, MaxInt)
        else
          Notiz.Text := TextMitFortsetzung(Ziel) +
            Copy(TextMitFortsetzung(K), Length(Wert) + 1, MaxInt);
      end
      else
        Notiz.Text := TextMitFortsetzung(K);
    end
    else if not SameText(K.Tag, 'CONC') and not SameText(K.Tag, 'CONT') then
    begin
      Kontext := AKontext;
      if Kontext <> '' then Kontext := Kontext + '/';
      LeseNotizen(K, ANotizen, Kontext + UpperCase(K.Tag));
    end;
  end;
end;

procedure TGedcomModell.LesePerson(AKnoten: TGedcomKnoten);
var
  Person: TGedcomPerson;
  Name, K, Ziel: TGedcomKnoten;
  Bezug: TGedcomFamilienbezug;
  I: Integer;
  Wert: string;
begin
  Person := TGedcomPerson.Create;
  Person.Knoten := AKnoten;
  FPersonen.Add(Person);
  Person.Kennung := AKnoten.Kennung;
  Name := AKnoten.Kind('NAME');
  if Name <> nil then
  begin
    Person.Name := Name.WertVon('SURN');
    Person.Vornamen := Name.WertVon('GIVN');
    if Person.Name = '' then
    begin
      I := Pos('/', Name.Wert);
      if I > 0 then
      begin
        Person.Vornamen := Trim(Copy(Name.Wert, 1, I - 1));
        Person.Name := Trim(Copy(Name.Wert, I + 1,
          Pos('/', Copy(Name.Wert, I + 1, Length(Name.Wert))) - 1));
      end;
    end;
  end;
  TextfaktenLesen(Name, '_RUFNAME', Person.Rufnamen);
  TextfaktenLesen(AKnoten, '_RUFNAME', Person.Rufnamen);
  Person.Geschlecht := AKnoten.WertVon('SEX');
  for I := 0 to AKnoten.KindAnzahl - 1 do
  begin
    K := AKnoten.Kindelemente[I];
    if SameText(K.Tag, 'NAME') then
    begin
      NamensfaktenLesen(K, Person.Fakten);
      if K <> Name then TextfaktenLesen(K, '_RUFNAME', Person.Rufnamen);
      TextfaktenLesen(K, 'NICK', Person.Spitznamen);
    end;
    if (SameText(K.Tag, 'NAME') and (K <> Name)) or
      SameText(K.Tag, 'ALIA') or SameText(K.Tag, 'AKA') then
    begin
      Wert := Trim(K.Wert);
      if (Length(Wert) > 1) and (Wert[1] = '@') and
        (Wert[Length(Wert)] = '@') then
      begin
        Ziel := FDokument.Objekt(Wert);
        if (Ziel <> nil) and SameText(Ziel.Tag, 'INDI') and
          (Ziel.Kind('NAME') <> nil) and (Trim(Ziel.WertVon('NAME')) <> '') then
          Wert := Ziel.WertVon('NAME')
        else
        begin
          Person.OffeneAlias.Add(UpperCase(K.Tag) + ' ' + Wert);
          Wert := '';
        end;
      end;
      Wert := Trim(StringReplace(Wert, '/', '', [rfReplaceAll]));
      if (Wert <> '') and (Person.AlternativeNamen.IndexOf(Wert) < 0) then
        Person.AlternativeNamen.Add(Wert);
    end;
    if SameText(K.Tag, 'FAMC') or SameText(K.Tag, 'FAMS') then
    begin
      Bezug := TGedcomFamilienbezug.Create;
      Bezug.Knoten := K;
      Bezug.Kennung := K.Wert;
      Bezug.Beziehung := K.WertVon('PEDI');
      if SameText(K.Tag, 'FAMC') then Person.KinderFamilien.Add(Bezug)
      else Person.PartnerFamilien.Add(Bezug);
    end;
  end;
  LeseEreignisseUndFakten(AKnoten, Person.Ereignisse, Person.Fakten);
  LeseNotizen(AKnoten, Person.Notizen, '');
  LeseQuellen(AKnoten, Person.Quellen, '', '', Person.Ereignisse, nil);
end;

procedure TGedcomModell.LeseFamilie(AKnoten: TGedcomKnoten);
var
  Familie: TGedcomFamilie;
  Liste: TGedcomKnoten;
  I: Integer;
  Kinder: TObjectList;
begin
  Familie := TGedcomFamilie.Create;
  Familie.Knoten := AKnoten;
  FFamilien.Add(Familie);
  Familie.Kennung := AKnoten.Kennung;
  Liste := AKnoten.Kind('HUSB');
  if Liste <> nil then Familie.Mann := Liste.Wert;
  Liste := AKnoten.Kind('WIFE');
  if Liste <> nil then Familie.Frau := Liste.Wert;
  Kinder := AKnoten.Kinder('CHIL');
  try
    for I := 0 to Kinder.Count - 1 do
      Familie.Kinder.Add(TGedcomKnoten(Kinder[I]).Wert);
  finally
    Kinder.Free;
  end;
  LeseEreignisseUndFakten(AKnoten, Familie.Ereignisse, Familie.Fakten);
  LeseNotizen(AKnoten, Familie.Notizen, '');
  LeseQuellen(AKnoten, Familie.Quellen, '', '', Familie.Ereignisse, nil);
end;

function TGedcomModell.Person(const AKennung: string): TGedcomPerson;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to FPersonen.Count - 1 do
    if TGedcomPerson(FPersonen[I]).Kennung = AKennung then
    begin
      Result := TGedcomPerson(FPersonen[I]);
      Exit;
    end;
end;

function TGedcomModell.Familie(const AKennung: string): TGedcomFamilie;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to FFamilien.Count - 1 do
    if TGedcomFamilie(FFamilien[I]).Kennung = AKennung then
    begin
      Result := TGedcomFamilie(FFamilien[I]);
      Exit;
    end;
end;

end.
