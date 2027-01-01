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
    FAlternativeNamen, FFamiliennamen, FOffeneAlias: TStringList;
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
    property Familiennamen: TStringList read FFamiliennamen;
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

uses AHNGedcomTags, AHNGedcomModellStrings, AHNHelpers;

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
    if SameText(K.Tag, GedTagCONC) then
      Result := Result + K.Wert
    else if SameText(K.Tag, GedTagCONT) then
      Result := Result + #13#10 + K.Wert;
  end;
end;

function GedcomNamensart(AName: TGedcomKnoten): string;
begin
  if AName = nil then
    Result := ''
  else
    Result := UpperCase(Trim(AName.WertVon(GedTagTYPE)));
end;

function GedcomNamensfeld(AName: TGedcomKnoten; const ATag: string): string;
var
  Knoten: TGedcomKnoten;
begin
  Result := '';
  if AName = nil then Exit;
  Knoten := AName.Kind(ATag);
  if Knoten <> nil then Result := TextMitFortsetzung(Knoten);
end;

function GedcomVornamen(AName: TGedcomKnoten): string;
var
  Trenner: Integer;
begin
  if AName = nil then
  begin
    Result := '';
    Exit;
  end;
  Result := GedcomNamensfeld(AName, GedTagGIVN);
  if Result = '' then
  begin
    Trenner := Pos('/', AName.Wert);
    if Trenner > 0 then
      Result := Copy(AName.Wert, 1, Trenner - 1);
  end;
  Result := GedcomVornamenNormalisieren(Trim(Result));
end;

function GedcomNachname(AName: TGedcomKnoten): string;
var
  Anfang, Ende: Integer;
begin
  Result := GedcomNamensfeld(AName, GedTagSURN);
  if (Result <> '') or (AName = nil) then Exit;
  Anfang := Pos('/', AName.Wert);
  if Anfang = 0 then Exit;
  Ende := Pos('/', Copy(AName.Wert, Anfang + 1, MaxInt));
  if Ende > 0 then
    Result := Trim(Copy(AName.Wert, Anfang + 1, Ende - 1));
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
    Hinzufuegen(Adressfeld(GedTagADR1));
    Hinzufuegen(Adressfeld(GedTagADR2));
    Hinzufuegen(Adressfeld(GedTagADR3));
    Ort := Trim(Adressfeld(GedTagPOST) + ' ' + Adressfeld(GedTagCITY));
    Hinzufuegen(Ort);
    Hinzufuegen(Adressfeld(GedTagSTAE));
    Hinzufuegen(Adressfeld(GedTagCTRY));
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
    if SameText(K.Tag, GedTagCONT) or SameText(K.Tag, GedTagCONC) then Continue;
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
    if not (SameText(K.Tag, GedTagNPFX) or SameText(K.Tag, GedTagSPFX) or
      SameText(K.Tag, GedTagNSFX)) then Continue;
    Fakt := TGedcomFakt.Create;
    Fakt.Knoten := K;
    Fakt.Tag := GedNamensfaktPraefix + UpperCase(K.Tag);
    Fakt.Wert := TextMitFortsetzung(K);
    Fakt.Unterstruktur := #13#10 + '  ' + GedTagNAME + ': ' + AName.Wert +
      FaktUnterstruktur(K, 1);
    AFakten.Add(Fakt);
  end;
end;

function IstEreignis(const ATag: string): Boolean;
begin
  Result := (ATag = GedTagBIRT) or (ATag = GedTagCHR) or (ATag = GedTagBAPM) or
    (ATag = GedTagBAP) or (ATag = GedTagDEAT) or (ATag = GedTagBURI) or
    (ATag = GedTagCREM) or (ATag = GedTagADOP) or (ATag = GedTagCONF) or (ATag = GedTagRESI) or
    (ATag = GedTagBARM) or (ATag = GedTagBASM) or (ATag = GedTagBLES) or
    (ATag = GedTagCENS) or (ATag = GedTagCHRA) or (ATag = GedTagFCOM) or
    (ATag = GedTagNATU) or (ATag = GedTagNATI) or (ATag = GedTagORDN) or
    (ATag = GedTagPROB) or (ATag = GedTagWILL) or
    (ATag = GedTagEMIG) or (ATag = GedTagIMMI) or (ATag = GedTagGRAD) or
    (ATag = GedTagEDUC) or (ATag = GedTagOCCU) or (ATag = GedTagRETI) or
    (ATag = GedTagENGA) or (ATag = GedTagMARR) or (ATag = GedTagDIV) or
    (ATag = GedTagDIVF) or (ATag = GedTagEVEN) or (ATag = GedTagFACT) or
    (ATag = GedTagDSCR);
end;

function EreignisZielfeld(const ATag: string): string;
begin
  if SameText(ATag, GedTagBIRT) then Result := GedZielfeldGeburt
  else if SameText(ATag, GedTagBAPM) or SameText(ATag, GedTagBAP) or
    SameText(ATag, GedTagCHR) then Result := GedZielfeldTaufe
  else if SameText(ATag, GedTagDEAT) then Result := GedZielfeldTod
  else if SameText(ATag, GedTagBURI) or SameText(ATag, GedTagCREM) then
    Result := GedZielfeldBestattung
  else if SameText(ATag, GedTagRESI) then Result := GedZielfeldWohnort
  else if SameText(ATag, GedTagOCCU) then Result := GedZielfeldBeruf
  else Result := GedZielfeldTagPraefix + UpperCase(ATag);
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
  FFamiliennamen := TStringList.Create;
  FOffeneAlias := TStringList.Create;
end;

destructor TGedcomPerson.Destroy;
begin
  FSpitznamen.Free;
  FRufnamen.Free;
  FOffeneAlias.Free;
  FFamiliennamen.Free;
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
  Objekte := ADokument.Objekte(GedTagINDI);
  with ADokument.Objekte(GedTagHEAD) do
  try
    if (Count > 0) and (TGedcomKnoten(Items[0]).Kind(GedTagPLAC) <> nil) then
      FOrtFormat := TGedcomKnoten(Items[0]).Kind(GedTagPLAC).WertVon(GedTagFORM);
  finally
    Free;
  end;
  try
    for I := 0 to Objekte.Count - 1 do
      LesePerson(TGedcomKnoten(Objekte[I]));
  finally
    Objekte.Free;
  end;
  Objekte := ADokument.Objekte(GedTagFAM);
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
      Ereignis.Typ := Kind.WertVon(GedTagTYPE);
      Ereignis.Datum := Kind.WertVon(GedTagDATE);
      Ereignis.Religion := Kind.WertVon(GedTagRELI);
      Ereignis.Ort := Kind.WertVon(GedTagPLAC);
      if SameText(Kind.Tag, GedTagRESI) and (Kind.Kind(GedTagADDR) <> nil) then
        Ereignis.Adresse := AdresseAlsText(Kind.Kind(GedTagADDR));
      if Kind.Kind(GedTagPLAC) <> nil then
        Ereignis.Ortsdaten := LeseOrt(Kind.Kind(GedTagPLAC));
      Ereignis.Quelle := Kind.WertVon(GedTagSOUR);
      Unter := Kind.Kind(GedTagFAMC);
      if Unter <> nil then
      begin
        Ereignis.Familie := Unter.Wert;
        Ereignis.AdoptivEltern := Unter.WertVon(GedTagADOP);
      end;
      Ereignis.Beschreibung := Kind.Wert;
      if SameText(Kind.Tag, GedTagDEAT) and SameText(AQuelle.Tag, GedTagINDI) then
        TextfaktenLesen(Kind, GedTagCAUS, Ereignis.Todesursachen);
      AEreignisse.Add(Ereignis);
      LeseNotizen(Kind, Ereignis.Notizen, '');
    end
    else if (UpperCase(Kind.Tag) <> GedTagNAME) and
      (UpperCase(Kind.Tag) <> GedTagSEX) and
      (UpperCase(Kind.Tag) <> GedTagFAMC) and
      (UpperCase(Kind.Tag) <> GedTagFAMS) and
      (UpperCase(Kind.Tag) <> GedTagHUSB) and
      (UpperCase(Kind.Tag) <> GedTagWIFE) and
      (UpperCase(Kind.Tag) <> GedTagCHIL) and
      (UpperCase(Kind.Tag) <> GedTagALIA) and
      (UpperCase(Kind.Tag) <> GedTagAKA) and
      (UpperCase(Kind.Tag) <> GedTagExtRUFNAME) and
      (UpperCase(Kind.Tag) <> GedTagSOUR) and
      (UpperCase(Kind.Tag) <> GedTagNOTE) then
    begin
      Fakt := TGedcomFakt.Create;
      Fakt.Knoten := Kind;
      Fakt.Tag := Kind.Tag;
      Fakt.Wert := Kind.Wert;
      if SameText(Kind.Tag, GedTagADDR) and
        (SameText(AQuelle.Tag, GedTagFAM) or SameText(AQuelle.Tag, GedTagINDI)) then
        Fakt.Wert := AdresseAlsText(Kind);
      if SameText(Kind.Tag, GedTagUID) or SameText(Kind.Tag, GedTagExtUID) or
        SameText(Kind.Tag, GedTagCHAN) or SameText(Kind.Tag, GedTagTITL) or
        SameText(Kind.Tag, GedTagPROP) or SameText(Kind.Tag, GedTagREFN) or
        SameText(Kind.Tag, GedTagRELI) or SameText(Kind.Tag, GedTagNCHI) or
        SameText(Kind.Tag, GedTagNMR) then
      begin
        Fakt.Wert := TextMitFortsetzung(Kind);
        Fakt.Unterstruktur := FaktUnterstruktur(Kind, 1);
        if SameText(Kind.Tag, GedTagCHAN) then
        begin
          Unter := Kind.Kind(GedTagDATE);
          if Unter <> nil then
          begin
            Fakt.AenderungsDatum := TextMitFortsetzung(Unter);
            Fakt.AenderungsZeit := Unter.WertVon(GedTagTIME);
          end;
          if Fakt.AenderungsZeit = '' then
            Fakt.AenderungsZeit := Kind.WertVon(GedTagTIME);
        end;
      end;
      if SameText(Kind.Tag, GedTagASSO) and SameText(AQuelle.Tag, GedTagINDI) then
      begin
        if (Length(Kind.Wert) > 2) and (Kind.Wert[1] = '@') and
          (Kind.Wert[Length(Kind.Wert)] = '@') then
        begin
          Fakt.Wert := '';
          Ziel := FDokument.Objekt(Kind.Wert);
          if (Ziel <> nil) and SameText(Ziel.Tag, GedTagINDI) then
          begin
            Unter := Ziel.Kind(GedTagNAME);
            if Unter <> nil then
            begin
              Fakt.Wert := Trim(StringReplace(Unter.Wert, '/', '', [rfReplaceAll]));
              if Fakt.Wert = '' then
                Fakt.Wert := Trim(Unter.WertVon(GedTagGIVN) + ' ' +
                  Unter.WertVon(GedTagSURN));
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
    if SameText(K.Tag, GedTagSOUR) then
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
        if SameText(Seite.Tag, GedTagPAGE) then
        begin
          if Q.Seite <> '' then Q.Seite := Q.Seite + #13#10;
          Q.Seite := Q.Seite + TextMitFortsetzung(Seite);
        end;
      end;
      if (Length(Q.Wert) > 1) and (Q.Wert[1] = '@') and
        (Q.Wert[Length(Q.Wert)] = '@') then
      begin
        Ziel := FDokument.Objekt(Q.Wert);
        if (Ziel <> nil) and SameText(Ziel.Tag, GedTagSOUR) then
        begin
          Titel := Ziel.Kind(GedTagTITL);
          if Titel <> nil then Q.Titel := TextMitFortsetzung(Titel);
        end;
      end
      else
        Q.Titel := TextMitFortsetzung(K);
      Q.Aufgeloest := Trim(Q.Titel) <> '';
    end
    else if not SameText(K.Tag, GedTagNOTE) and not SameText(K.Tag, GedTagCONT) and
      not SameText(K.Tag, GedTagCONC) then
    begin
      Kontext := AKontext;
      if Kontext <> '' then Kontext := Kontext + '/';
      Kontext := Kontext + UpperCase(K.Tag);
      Typ := ATyp;
      if AKontext = '' then Typ := K.WertVon(GedTagTYPE);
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
  Ziel, Map, NameKnoten: TGedcomKnoten;
  BesuchteOrte: TStringList;
  P, I: Integer;
  FormatText, Rest, Teil, NameAusLoc: string;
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
      if SameText(Knoten.Tag, GedTagNAME) then
      begin
        Ortsname := TGedcomOrtsname.Create;
        Ortsname.Wert := TextMitFortsetzung(Knoten);
        Ortsname.Sprache := Knoten.WertVon(GedTagLANG);
        Ortsname.Typ := AOrt.WertVon(GedTagTYPE);
        if Ortsname.Wert <> '' then Result.Ortsnamen.Add(Ortsname)
        else Ortsname.Free;
      end
      else if SameText(Knoten.Tag, GedTagExtLOC) then
      begin
        Verweis := FDokument.Objekt(Knoten.Wert);
        if (Verweis <> nil) and SameText(Verweis.Tag, GedTagExtLOC) then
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
  FormatText := AKnoten.WertVon(GedTagFORM);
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
          if SameText(Teil, GedOrtsformatKreis) or
            SameText(Teil, GedOrtsformatLandkreis) or
            SameText(Teil, GedOrtsformatCounty) then
            Result.Kreis := Rest
          else if SameText(Teil, GedOrtsformatBundesland) or
            SameText(Teil, GedOrtsformatReichsgau) or
            SameText(Teil, GedOrtsformatState) then
            Result.Bundesland := Rest
          else if SameText(Teil, GedOrtsformatStaat) or
            SameText(Teil, GedOrtsformatCountry) then Result.Staat := Rest
          else if SameText(Teil, GedOrtsformatRegierungsbezirk) then
            Result.Regierungsbezirk := Rest;
        end;
    finally
      Werte.Free;
      Namen.Free;
    end;
  end;
  Result.Kennung := AKnoten.WertVon(GedTagExtLOC);
  Ziel := nil;
  if Result.Kennung <> '' then Ziel := FDokument.Objekt(Result.Kennung);
  if (Ziel <> nil) and SameText(Ziel.Tag, GedTagExtLOC) then
  begin
    OrtsnamenLesen(Ziel);
    { Der _LOC-NAME ist der vollstaendige Ortsname. PLAC zerlegt seinen
      Wert dagegen an jedem Komma; ein Komma im Ortsnamen wuerde sonst
      den Namen abschneiden. }
    NameKnoten := Ziel.Kind(GedTagNAME);
    if NameKnoten <> nil then
    begin
      NameAusLoc := Trim(TextMitFortsetzung(NameKnoten));
      if NameAusLoc <> '' then Result.Name := NameAusLoc;
    end;
    Result.PLZ := Ziel.WertVon(GedTagExtPOST);
    if Result.PLZ = '' then
      Result.PLZ := Ziel.WertVon(GedTagExtFPOST);
    if Trim(Ziel.WertVon(GedTagExtFCNTY)) <> '' then
      Result.Kreis := Trim(Ziel.WertVon(GedTagExtFCNTY));
    if Trim(Ziel.WertVon(GedTagExtFSTAE)) <> '' then
      Result.Bundesland := Trim(Ziel.WertVon(GedTagExtFSTAE));
    if Trim(Ziel.WertVon(GedTagExtFCTRY)) <> '' then
      Result.Staat := Trim(Ziel.WertVon(GedTagExtFCTRY));
    Result.Gov := Ziel.WertVon(GedTagExtGOV);
    Result.Maid := Ziel.WertVon(GedTagExtMAIDENHEAD);
    Map := Ziel.Kind(GedTagMAP);
    if Map <> nil then
    begin
      Result.Breite := Map.WertVon(GedTagLATI);
      Result.Laenge := Map.WertVon(GedTagLONG);
    end;
  end
  else if Result.Kennung <> '' then
  begin
    Result.ReferenzFehlt := True;
  end;
  if AKnoten.WertVon(GedTagExtGOV) <> '' then
    Result.Gov := AKnoten.WertVon(GedTagExtGOV);
  Map := AKnoten.Kind(GedTagMAP);
  if Map <> nil then
  begin
    if Map.WertVon(GedTagLATI) <> '' then Result.Breite := Map.WertVon(GedTagLATI);
    if Map.WertVon(GedTagLONG) <> '' then Result.Laenge := Map.WertVon(GedTagLONG);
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
    if SameText(K.Tag, GedTagNOTE) then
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
          Notiz.ReferenzFehlt := not SameText(Ziel.Tag, GedTagNOTE);
        if Notiz.ReferenzFehlt then
          Notiz.Text := Copy(TextMitFortsetzung(K), Length(Wert) + 1, MaxInt)
        else
          Notiz.Text := TextMitFortsetzung(Ziel) +
            Copy(TextMitFortsetzung(K), Length(Wert) + 1, MaxInt);
      end
      else
        Notiz.Text := TextMitFortsetzung(K);
    end
    else if not SameText(K.Tag, GedTagCONC) and not SameText(K.Tag, GedTagCONT) then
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
  Name, K, Ziel, Geburtsname, Standardname, VerheirateterName: TGedcomKnoten;
  Bezug: TGedcomFamilienbezug;
  I: Integer;
  Wert, Namensart: string;
begin
  Person := TGedcomPerson.Create;
  Person.Knoten := AKnoten;
  FPersonen.Add(Person);
  Person.Kennung := AKnoten.Kennung;
  Name := nil;
  Geburtsname := nil;
  Standardname := nil;
  VerheirateterName := nil;
  for I := 0 to AKnoten.KindAnzahl - 1 do
  begin
    K := AKnoten.Kindelemente[I];
    if not SameText(K.Tag, GedTagNAME) then Continue;
    Namensart := GedcomNamensart(K);
    if SameText(Namensart, 'BIRTH') or SameText(Namensart, 'MAIDEN') then
    begin
      if Geburtsname = nil then Geburtsname := K;
    end
    else if SameText(Namensart, 'MARRIED') then
    begin
      if VerheirateterName = nil then VerheirateterName := K;
    end
    else if (Namensart = '') and (Standardname = nil) then
      Standardname := K;
  end;
  Name := Geburtsname;
  if Name = nil then Name := Standardname;
  if Name = nil then Name := VerheirateterName;
  if Name <> nil then
  begin
    Person.Vornamen := GedcomVornamen(Name);
    if not (SameText(GedcomNamensart(Name), 'MARRIED') and
      (Geburtsname = nil)) then
      Person.Name := GedcomNachname(Name);
  end;
  TextfaktenLesen(Name, GedTagExtRUFNAME, Person.Rufnamen);
  TextfaktenLesen(AKnoten, GedTagExtRUFNAME, Person.Rufnamen);
  Person.Geschlecht := AKnoten.WertVon(GedTagSEX);
  for I := 0 to AKnoten.KindAnzahl - 1 do
  begin
    K := AKnoten.Kindelemente[I];
    if SameText(K.Tag, GedTagNAME) then
    begin
      NamensfaktenLesen(K, Person.Fakten);
      if K <> Name then TextfaktenLesen(K, GedTagExtRUFNAME, Person.Rufnamen);
      TextfaktenLesen(K, GedTagNICK, Person.Spitznamen);
      if SameText(GedcomNamensart(K), 'MARRIED') then
      begin
        Wert := GedcomNachname(K);
        if (Wert <> '') and (Person.Familiennamen.IndexOf(Wert) < 0) then
          Person.Familiennamen.Add(Wert);
      end;
    end;
    if (SameText(K.Tag, GedTagNAME) and (K <> Name)) or
      SameText(K.Tag, GedTagALIA) or SameText(K.Tag, GedTagAKA) then
    begin
      if SameText(K.Tag, GedTagNAME) and
        SameText(GedcomNamensart(K), 'MARRIED') then Continue;
      Wert := Trim(K.Wert);
      if (Length(Wert) > 1) and (Wert[1] = '@') and
        (Wert[Length(Wert)] = '@') then
      begin
        Ziel := FDokument.Objekt(Wert);
        if (Ziel <> nil) and SameText(Ziel.Tag, GedTagINDI) and
          (Ziel.Kind(GedTagNAME) <> nil) and (Trim(Ziel.WertVon(GedTagNAME)) <> '') then
          Wert := Ziel.WertVon(GedTagNAME)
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
    if SameText(K.Tag, GedTagFAMC) or SameText(K.Tag, GedTagFAMS) then
    begin
      Bezug := TGedcomFamilienbezug.Create;
      Bezug.Knoten := K;
      Bezug.Kennung := K.Wert;
      Bezug.Beziehung := K.WertVon(GedTagPEDI);
      if SameText(K.Tag, GedTagFAMC) then Person.KinderFamilien.Add(Bezug)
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
  Liste := AKnoten.Kind(GedTagHUSB);
  if Liste <> nil then Familie.Mann := Liste.Wert;
  Liste := AKnoten.Kind(GedTagWIFE);
  if Liste <> nil then Familie.Frau := Liste.Wert;
  Kinder := AKnoten.Kinder(GedTagCHIL);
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
