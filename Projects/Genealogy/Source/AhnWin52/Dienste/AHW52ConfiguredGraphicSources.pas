unit AHW52ConfiguredGraphicSources;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, DB, AHNDatenmodul, AHNGrafikTextQuelle, AHNGrafikPersonenQuelle,
  AHNVorfahrenGrafikQuelle, AHNNachfahrenGrafikQuelle, AHNFaecherQuelle,
  AHNVorfahrenSpiegelQuelle, AHNNachfahrenSpiegelQuelle,
  AHW52GraphicSnapshot, AHW52PicturesViewModel, AHNVerwandtschaftsLayout,
  SysUtils;

type
  TAHW52GraphicTextSource = class;
  TAHW52GraphicPersonSource = class;
  TAHW52AncestorGraphicSource = class;
  TAHW52DescendantGraphicSource = class;
  TAHW52FanGraphicSource = class;
  TAHW52AncestorMirrorSource = class;
  TAHW52DescendantMirrorSource = class;

  TAHW52ConfiguredGraphicSources = class
  private
    FSnapshot: IAHW52GraphicSnapshot;
    FCurrentPerson: Integer;
    FPictures: IAHW52PicturesViewModel;
  public
    constructor Create(AModule: TDataModule2; ASource: TDataSource);
    function NewTextSource: TAHW52GraphicTextSource;
    function NewPersonSource: TAHW52GraphicPersonSource;
    function NewAncestorSource: TAHW52AncestorGraphicSource;
    function NewDescendantSource: TAHW52DescendantGraphicSource;
    function NewFanSource: TAHW52FanGraphicSource;
    function NewAncestorMirrorSource: TAHW52AncestorMirrorSource;
    function NewDescendantMirrorSource: TAHW52DescendantMirrorSource;
    property CurrentPerson: Integer read FCurrentPerson;
  end;

  TAHW52GraphicTextSource = class(TGrafikTextQuelle)
  private
    FSnapshot: IAHW52GraphicSnapshot;
    FCurrent: TAHW52GraphicPerson;
  public
    constructor Create(const ASnapshot: IAHW52GraphicSnapshot);
    procedure Standardindex; override;
    procedure Positioniere(ANummer: Integer); override;
    procedure ErstelleTexte(APartner: Integer; const AModus: AnsiString;
      AReligion, ABeruf, AHausname: Boolean; AZeilen: TStrings); override;
  end;

  TAHW52GraphicPersonSource = class(TGrafikPersonenQuelle)
  private
    FSnapshot: IAHW52GraphicSnapshot;
    FCurrent: TAHW52GraphicPerson;
  public
    constructor Create(const ASnapshot: IAHW52GraphicSnapshot);
    procedure Positioniere(ANummer: Integer); override;
    function Name: AnsiString; override;
    function Vornamen: AnsiString; override;
  end;

  TAHW52AncestorGraphicSource = class(TVorfahrenGrafikQuelle)
  private
    FSnapshot: IAHW52GraphicSnapshot;
    FPictures: IAHW52PicturesViewModel;
    FCurrent: TAHW52GraphicPerson;
  public
    constructor Create(const ASnapshot: IAHW52GraphicSnapshot;
      const APictures: IAHW52PicturesViewModel);
    procedure Oeffne; override;
    procedure Positioniere(ANummer: Integer); override;
    function AktuellePerson: TGrafikPersonStammdaten; override;
    function Bild(ANummer: Integer): IAHNGrafikBild; override;
  end;

  TAHW52DescendantGraphicSource = class(TNachfahrenGrafikQuelle)
  private
    FSnapshot: IAHW52GraphicSnapshot;
    FPictures: IAHW52PicturesViewModel;
    FCurrent: TAHW52GraphicPerson;
    FConnections: TAHW52GraphicMarriages;
    FConnectionIndex, FYearFilter: Integer;
    function PassesYearFilter(const APerson: TAHW52GraphicPerson): Boolean;
  public
    constructor Create(const ASnapshot: IAHW52GraphicSnapshot;
      const APictures: IAHW52PicturesViewModel);
    function PruefeStart(ANummer, AJahresfilter: Integer): Boolean; override;
    procedure Standardindex; override;
    function Positioniere(ANummer: Integer): Boolean; override;
    function AktuellePerson: TGrafikPersonStammdaten; override;
    function StarteVerbindungen(ANummer: Integer): Boolean; override;
    function VerbindungAktiv(ANummer: Integer): Boolean; override;
    function Partnernummer: Integer; override;
    procedure NaechsteVerbindung; override;
    function KinderZuPartner(ANummer: Integer;
      const APartnerGeschlecht: AnsiString): TGrafikKinder; override;
    function DirekteKinder(ANummer: Integer): TGrafikKindListe; override;
    function Bild(ANummer: Integer): IAHNGrafikBild; override;
  end;

  TAHW52FanGraphicSource = class(TFaecherQuelle)
  private
    FSnapshot: IAHW52GraphicSnapshot;
  public
    constructor Create(const ASnapshot: IAHW52GraphicSnapshot);
    procedure Oeffne; override;
    function LesePerson(ANummer: Integer;
      out APerson: TFaecherPerson): Boolean; override;
  end;

  TAHW52AncestorMirrorSource = class(TVorfahrenSpiegelQuelle)
  private
    FSnapshot: IAHW52GraphicSnapshot;
  public
    constructor Create(const ASnapshot: IAHW52GraphicSnapshot);
    procedure Oeffne(ANummer: Integer); override;
    function LesePerson(ANummer: Integer): TSpiegelPerson; override;
    function LeseVerbindung(ANummer, APartner: Integer;
      out AVerbindung: TSpiegelVerbindung): Boolean; override;
    procedure Positioniere(ANummer: Integer); override;
  end;

  TAHW52DescendantMirrorSource = class(TNachfahrenSpiegelQuelle)
  private
    FSnapshot: IAHW52GraphicSnapshot;
  public
    constructor Create(const ASnapshot: IAHW52GraphicSnapshot);
    procedure Oeffne(ANummer: Integer); override;
    function LesePerson(ANummer: Integer): TGrafikPersonStammdaten; override;
    function LeseVerbindungen(ANummer: Integer): TNachfSpiegelVerbindungen; override;
    function LeseKinder(ANummer: Integer;
      const AGeschlecht: AnsiString): TGrafikKinder; override;
    procedure Schliesse(ANummer: Integer); override;
  end;

implementation

uses Generics.Collections, AHW52ConfiguredGraphicSnapshot,
  AHNVerwandtschaftsTextModell, AHW52PictureGalleryContracts;

type
  TAHW52GraphicPortrait = class(TInterfacedObject, IAHNGrafikBild)
  private
    FPictures: IAHW52PicturesViewModel;
    FNumber: Integer;
  public
    constructor Create(const APictures: IAHW52PicturesViewModel; ANumber: Integer);
    function Laden: TBytes;
  end;

constructor TAHW52GraphicPortrait.Create(
  const APictures: IAHW52PicturesViewModel; ANumber: Integer);
begin
  inherited Create;
  FPictures := APictures;
  FNumber := ANumber;
end;

function RequirePerson(const ASnapshot: IAHW52GraphicSnapshot;
  ANumber: Integer): TAHW52GraphicPerson;
begin
  if (ASnapshot = nil) or not ASnapshot.PersonByNumber(ANumber, Result) then
    raise EDatabaseError.CreateFmt(
      'Die Personennummer %d ist im Grafik-Snapshot nicht vorhanden.',
      [ANumber]);
end;

function ToPersonData(const APerson: TAHW52GraphicPerson):
  TGrafikPersonStammdaten;
begin
  Result := Default(TGrafikPersonStammdaten);
  Result.Nummer := APerson.Number;
  Result.Vater := APerson.Father;
  Result.Mutter := APerson.Mother;
  Result.ID := APerson.ID;
  Result.Geschlecht := APerson.Gender;
end;

function ToGraphicEvent(const AEvent: TAHW52GraphicEvent): TGrafikEreignis;
begin
  Result.Tag := AEvent.Day;
  Result.Monat := AEvent.Month;
  Result.Jahr := AEvent.Year;
  Result.Ort := AEvent.Place;
end;

function ToConnection(const AMarriage: TAHW52GraphicMarriage):
  TGrafikVerbindung;
begin
  Result.Art := AMarriage.Kind;
  Result.Standesamt := ToGraphicEvent(AMarriage.Civil);
  Result.Kirche := ToGraphicEvent(AMarriage.Church);
end;

function TAHW52GraphicPortrait.Laden: TBytes;
var
  Images: TAHW52PictureImages;
  I: Integer;
begin
  Result := nil;
  if FPictures = nil then Exit;
  Images := FPictures.LoadPersonPictures(FNumber);
  for I := 0 to High(Images) do
    if Images[I].Slot = 2 then
    begin
      if Images[I].ErrorMessage = '' then Result := Images[I].Content;
      Exit;
    end;
end;

constructor TAHW52ConfiguredGraphicSources.Create(AModule: TDataModule2;
  ASource: TDataSource);
begin
  inherited Create;
  if (AModule = nil) or (ASource = nil) or (ASource.DataSet = nil) then
    raise EArgumentNilException.Create('AModule/ASource');
  FSnapshot := LoadConfiguredGraphicSnapshot(AModule, ASource);
  FCurrentPerson := ASource.DataSet.FieldByName('Nummer').AsInteger;
  if FCurrentPerson <= 0 then
    raise EDatabaseError.Create('Die ausgewählte Personennummer ist ungültig.');
  FPictures := CreateAHW52PicturesViewModel(
    CreateConfiguredPictureDataModuleAdapter(AModule));
end;

function TAHW52ConfiguredGraphicSources.NewTextSource:
  TAHW52GraphicTextSource;
begin
  Result := TAHW52GraphicTextSource.Create(FSnapshot);
end;

function TAHW52ConfiguredGraphicSources.NewPersonSource:
  TAHW52GraphicPersonSource;
begin
  Result := TAHW52GraphicPersonSource.Create(FSnapshot);
end;

function TAHW52ConfiguredGraphicSources.NewAncestorSource:
  TAHW52AncestorGraphicSource;
begin
  Result := TAHW52AncestorGraphicSource.Create(FSnapshot, FPictures);
end;

function TAHW52ConfiguredGraphicSources.NewDescendantSource:
  TAHW52DescendantGraphicSource;
begin
  Result := TAHW52DescendantGraphicSource.Create(FSnapshot, FPictures);
end;

function TAHW52ConfiguredGraphicSources.NewFanSource:
  TAHW52FanGraphicSource;
begin
  Result := TAHW52FanGraphicSource.Create(FSnapshot);
end;

function TAHW52ConfiguredGraphicSources.NewAncestorMirrorSource:
  TAHW52AncestorMirrorSource;
begin
  Result := TAHW52AncestorMirrorSource.Create(FSnapshot);
end;

function TAHW52ConfiguredGraphicSources.NewDescendantMirrorSource:
  TAHW52DescendantMirrorSource;
begin
  Result := TAHW52DescendantMirrorSource.Create(FSnapshot);
end;

constructor TAHW52GraphicTextSource.Create(
  const ASnapshot: IAHW52GraphicSnapshot);
begin
  inherited Create;
  if ASnapshot = nil then raise EArgumentNilException.Create('ASnapshot');
  FSnapshot := ASnapshot;
end;

procedure TAHW52GraphicTextSource.Standardindex;
begin
end;

procedure TAHW52GraphicTextSource.Positioniere(ANummer: Integer);
begin
  FCurrent := RequirePerson(FSnapshot, ANummer);
end;

procedure TAHW52GraphicTextSource.ErstelleTexte(APartner: Integer;
  const AModus: AnsiString; AReligion, ABeruf, AHausname: Boolean;
  AZeilen: TStrings);
var
  Person: TAHW52GraphicPerson;
  Verbindungen: TAHW52GraphicMarriages;
  ModellPerson: TGrafikPerson;
  ModellVerbindungen: TGrafikVerbindungen;
  Optionen: TGrafikTextOptionen;
  I: Integer;
begin
  if AZeilen = nil then raise EArgumentNilException.Create('AZeilen');
  Person := FCurrent;
  ModellPerson := Default(TGrafikPerson);
  ModellPerson.Name := Person.Surname;
  ModellPerson.Vornamen := Person.GivenNames;
  ModellPerson.Religion := Person.Religion;
  ModellPerson.Beruf := Person.Profession;
  ModellPerson.Hausname := Person.HouseName;
  ModellPerson.Geburt := ToGraphicEvent(Person.Birth);
  ModellPerson.Taufe := ToGraphicEvent(Person.Baptism);
  ModellPerson.Tod := ToGraphicEvent(Person.Death);
  ModellPerson.Begraebnis := ToGraphicEvent(Person.Burial);
  Verbindungen := FSnapshot.MarriagesFor(APartner);
  ModellVerbindungen := nil;
  SetLength(ModellVerbindungen, Length(Verbindungen));
  for I := 0 to High(Verbindungen) do
    ModellVerbindungen[I] := ToConnection(Verbindungen[I]);
  Optionen := Default(TGrafikTextOptionen);
  Optionen.Religion := AReligion;
  Optionen.Beruf := ABeruf;
  Optionen.Hausname := AHausname;
  Optionen.Vorfahren := Pos('Vorgr', AModus) = 1;
  Optionen.Nachfahren := Pos('Nachgr', AModus) = 1;
  Optionen.MitVerbindungen := Optionen.Vorfahren or Optionen.Nachfahren;
  ErzeugeGrafiktexte(ModellPerson, ModellVerbindungen, Optionen, AZeilen);
end;

constructor TAHW52GraphicPersonSource.Create(
  const ASnapshot: IAHW52GraphicSnapshot);
begin
  inherited Create;
  if ASnapshot = nil then raise EArgumentNilException.Create('ASnapshot');
  FSnapshot := ASnapshot;
end;

procedure TAHW52GraphicPersonSource.Positioniere(ANummer: Integer);
begin
  FCurrent := RequirePerson(FSnapshot, ANummer);
end;

function TAHW52GraphicPersonSource.Name: AnsiString;
begin
  Result := FCurrent.Surname;
end;

function TAHW52GraphicPersonSource.Vornamen: AnsiString;
begin
  Result := FCurrent.GivenNames;
end;

constructor TAHW52AncestorGraphicSource.Create(
  const ASnapshot: IAHW52GraphicSnapshot; const APictures: IAHW52PicturesViewModel);
begin
  inherited Create;
  if ASnapshot = nil then raise EArgumentNilException.Create('ASnapshot');
  FSnapshot := ASnapshot;
  FPictures := APictures;
end;

procedure TAHW52AncestorGraphicSource.Oeffne;
begin
end;

procedure TAHW52AncestorGraphicSource.Positioniere(ANummer: Integer);
begin
  FCurrent := RequirePerson(FSnapshot, ANummer);
end;

function TAHW52AncestorGraphicSource.AktuellePerson:
  TGrafikPersonStammdaten;
begin
  Result := ToPersonData(FCurrent);
end;

function TAHW52AncestorGraphicSource.Bild(ANummer: Integer): IAHNGrafikBild;
begin
  RequirePerson(FSnapshot, ANummer);
  if FPictures = nil then Exit(nil);
  Result := TAHW52GraphicPortrait.Create(FPictures, ANummer);
end;

constructor TAHW52DescendantGraphicSource.Create(
  const ASnapshot: IAHW52GraphicSnapshot; const APictures: IAHW52PicturesViewModel);
begin
  inherited Create;
  if ASnapshot = nil then raise EArgumentNilException.Create('ASnapshot');
  FSnapshot := ASnapshot;
  FPictures := APictures;
end;

function TAHW52DescendantGraphicSource.PassesYearFilter(
  const APerson: TAHW52GraphicPerson): Boolean;
var
  YearText: string;
begin
  if FYearFilter <= 1 then Exit(True);
  YearText := IntToStr(FYearFilter);
  Result := (APerson.Birth.Year = '') or
    (CompareStr(APerson.Birth.Year, YearText) <= 0);
  Result := Result and ((APerson.Baptism.Year = '') or
    (CompareStr(APerson.Baptism.Year, YearText) <= 0));
end;

function TAHW52DescendantGraphicSource.PruefeStart(ANummer,
  AJahresfilter: Integer): Boolean;
var
  Person: TAHW52GraphicPerson;
begin
  FYearFilter := AJahresfilter;
  Result := FSnapshot.PersonByNumber(ANummer, Person) and
    PassesYearFilter(Person);
end;

procedure TAHW52DescendantGraphicSource.Standardindex;
begin
end;

function TAHW52DescendantGraphicSource.Positioniere(ANummer: Integer): Boolean;
begin
  Result := FSnapshot.PersonByNumber(ANummer, FCurrent) and
    PassesYearFilter(FCurrent);
end;

function TAHW52DescendantGraphicSource.AktuellePerson:
  TGrafikPersonStammdaten;
begin
  Result := ToPersonData(FCurrent);
end;

function TAHW52DescendantGraphicSource.StarteVerbindungen(
  ANummer: Integer): Boolean;
begin
  FConnections := FSnapshot.MarriagesFor(ANummer);
  FConnectionIndex := 0;
  Result := Length(FConnections) > 0;
end;

function TAHW52DescendantGraphicSource.VerbindungAktiv(
  ANummer: Integer): Boolean;
begin
  Result := (FConnectionIndex >= 0) and
    (FConnectionIndex < Length(FConnections)) and
    (FConnections[FConnectionIndex].OwnerNumber = ANummer);
end;

function TAHW52DescendantGraphicSource.Partnernummer: Integer;
begin
  if (FConnectionIndex < 0) or
     (FConnectionIndex >= Length(FConnections)) then
    raise EInvalidOperation.Create('Kein aktiver Grafikpartner.');
  Result := FConnections[FConnectionIndex].PartnerNumber;
end;

procedure TAHW52DescendantGraphicSource.NaechsteVerbindung;
begin
  Inc(FConnectionIndex);
end;

function TAHW52DescendantGraphicSource.KinderZuPartner(ANummer: Integer;
  const APartnerGeschlecht: AnsiString): TGrafikKinder;
var
  Kinder: TAHW52GraphicNumbers;
  Kind: TAHW52GraphicPerson;
  I, Count: Integer;
  Vaterrolle: Boolean;
begin
  Result := nil;
  if UpperCase(APartnerGeschlecht) = 'M' then Vaterrolle := True
  else if UpperCase(APartnerGeschlecht) = 'W' then Vaterrolle := False
  else Exit;
  Kinder := FSnapshot.ChildrenFor(ANummer, Vaterrolle);
  Count := 0;
  for I := 0 to High(Kinder) do
  begin
    if not FSnapshot.PersonByNumber(Kinder[I], Kind) then Continue;
    Inc(Count);
    SetLength(Result, Count);
    Result[Count - 1].Nummer := Kind.Number;
    if Vaterrolle then Result[Count - 1].AndererElternteil := Kind.Mother
    else Result[Count - 1].AndererElternteil := Kind.Father;
  end;
end;

function TAHW52DescendantGraphicSource.DirekteKinder(
  ANummer: Integer): TGrafikKindListe;
var
  FatherChildren, MotherChildren: TAHW52GraphicNumbers;
  Seen: specialize TDictionary<LongInt, Boolean>;
  I, Count: Integer;
begin
  FatherChildren := FSnapshot.ChildrenFor(ANummer, True);
  MotherChildren := FSnapshot.ChildrenFor(ANummer, False);
  Seen := specialize TDictionary<LongInt, Boolean>.Create;
  try
    Result := nil;
    Count := 0;
    for I := 0 to High(FatherChildren) do
      if not Seen.ContainsKey(FatherChildren[I]) then
      begin
        Seen.Add(FatherChildren[I], True);
        SetLength(Result, Count + 1);
        Result[Count] := FatherChildren[I];
        Inc(Count);
      end;
    for I := 0 to High(MotherChildren) do
      if not Seen.ContainsKey(MotherChildren[I]) then
      begin
        Seen.Add(MotherChildren[I], True);
        SetLength(Result, Count + 1);
        Result[Count] := MotherChildren[I];
        Inc(Count);
      end;
  finally
    Seen.Free;
  end;
end;

function TAHW52DescendantGraphicSource.Bild(
  ANummer: Integer): IAHNGrafikBild;
begin
  RequirePerson(FSnapshot, ANummer);
  if FPictures = nil then Exit(nil);
  Result := TAHW52GraphicPortrait.Create(FPictures, ANummer);
end;

constructor TAHW52FanGraphicSource.Create(
  const ASnapshot: IAHW52GraphicSnapshot);
begin
  inherited Create;
  if ASnapshot = nil then raise EArgumentNilException.Create('ASnapshot');
  FSnapshot := ASnapshot;
end;

procedure TAHW52FanGraphicSource.Oeffne;
begin
end;

function TAHW52FanGraphicSource.LesePerson(ANummer: Integer;
  out APerson: TFaecherPerson): Boolean;
var
  Person: TAHW52GraphicPerson;
begin
  Result := FSnapshot.PersonByNumber(ANummer, Person);
  APerson := Default(TFaecherPerson);
  if not Result then Exit;
  APerson.Nummer := Person.Number;
  APerson.Vater := Person.Father;
  APerson.Mutter := Person.Mother;
  APerson.Name := Person.Surname;
  APerson.Vornamen := Person.GivenNames;
  APerson.Geburtsjahr := Person.Birth.Year;
  APerson.Sterbejahr := Person.Death.Year;
end;

constructor TAHW52AncestorMirrorSource.Create(
  const ASnapshot: IAHW52GraphicSnapshot);
begin
  inherited Create;
  if ASnapshot = nil then raise EArgumentNilException.Create('ASnapshot');
  FSnapshot := ASnapshot;
end;

procedure TAHW52AncestorMirrorSource.Oeffne(ANummer: Integer);
begin
  RequirePerson(FSnapshot, ANummer);
end;

function TAHW52AncestorMirrorSource.LesePerson(ANummer: Integer): TSpiegelPerson;
var
  Person: TAHW52GraphicPerson;
begin
  Person := RequirePerson(FSnapshot, ANummer);
  Result := Default(TSpiegelPerson);
  Result.Nummer := Person.Number;
  Result.Vater := Person.Father;
  Result.Mutter := Person.Mother;
  Result.Geschlecht := Person.Gender;
  Result.ID := Person.ID;
  Result.Religion := Person.Religion;
end;

function TAHW52AncestorMirrorSource.LeseVerbindung(ANummer,
  APartner: Integer; out AVerbindung: TSpiegelVerbindung): Boolean;
var
  Verbindungen: TAHW52GraphicMarriages;
  I: Integer;
begin
  AVerbindung := Default(TSpiegelVerbindung);
  Verbindungen := FSnapshot.MarriagesFor(ANummer);
  for I := 0 to High(Verbindungen) do
    if Verbindungen[I].PartnerNumber = APartner then
    begin
      AVerbindung.Art := Verbindungen[I].Kind;
      AVerbindung.SaTag := Verbindungen[I].Civil.Day;
      AVerbindung.SaMonat := Verbindungen[I].Civil.Month;
      AVerbindung.SaJahr := Verbindungen[I].Civil.Year;
      AVerbindung.SaOrt := Verbindungen[I].Civil.Place;
      AVerbindung.HTag := Verbindungen[I].Church.Day;
      AVerbindung.HMonat := Verbindungen[I].Church.Month;
      AVerbindung.HJahr := Verbindungen[I].Church.Year;
      AVerbindung.HOrt := Verbindungen[I].Church.Place;
      Exit(True);
    end;
  Result := False;
end;

procedure TAHW52AncestorMirrorSource.Positioniere(ANummer: Integer);
begin
  RequirePerson(FSnapshot, ANummer);
end;

constructor TAHW52DescendantMirrorSource.Create(
  const ASnapshot: IAHW52GraphicSnapshot);
begin
  inherited Create;
  if ASnapshot = nil then raise EArgumentNilException.Create('ASnapshot');
  FSnapshot := ASnapshot;
end;

procedure TAHW52DescendantMirrorSource.Oeffne(ANummer: Integer);
begin
  RequirePerson(FSnapshot, ANummer);
end;

function TAHW52DescendantMirrorSource.LesePerson(
  ANummer: Integer): TGrafikPersonStammdaten;
begin
  Result := ToPersonData(RequirePerson(FSnapshot, ANummer));
end;

function TAHW52DescendantMirrorSource.LeseVerbindungen(
  ANummer: Integer): TNachfSpiegelVerbindungen;
var
  Verbindungen: TAHW52GraphicMarriages;
  I: Integer;
begin
  Verbindungen := FSnapshot.MarriagesFor(ANummer);
  Result := nil;
  SetLength(Result, Length(Verbindungen));
  for I := 0 to High(Verbindungen) do
  begin
    Result[I].Partner := Verbindungen[I].PartnerNumber;
    Result[I].Ereignis.Art := Verbindungen[I].Kind;
    Result[I].Ereignis.SaTag := Verbindungen[I].Civil.Day;
    Result[I].Ereignis.SaMonat := Verbindungen[I].Civil.Month;
    Result[I].Ereignis.SaJahr := Verbindungen[I].Civil.Year;
    Result[I].Ereignis.SaOrt := Verbindungen[I].Civil.Place;
    Result[I].Ereignis.HTag := Verbindungen[I].Church.Day;
    Result[I].Ereignis.HMonat := Verbindungen[I].Church.Month;
    Result[I].Ereignis.HJahr := Verbindungen[I].Church.Year;
    Result[I].Ereignis.HOrt := Verbindungen[I].Church.Place;
  end;
end;

function TAHW52DescendantMirrorSource.LeseKinder(ANummer: Integer;
  const AGeschlecht: AnsiString): TGrafikKinder;
var
  Kinder: TAHW52GraphicNumbers;
  Person: TAHW52GraphicPerson;
  I: Integer;
  Vaterrolle: Boolean;
begin
  Result := nil;
  if UpperCase(AGeschlecht) = 'M' then Vaterrolle := True
  else if UpperCase(AGeschlecht) = 'W' then Vaterrolle := False
  else Exit;
  Kinder := FSnapshot.ChildrenFor(ANummer, Vaterrolle);
  SetLength(Result, Length(Kinder));
  for I := 0 to High(Kinder) do
  begin
    Person := RequirePerson(FSnapshot, Kinder[I]);
    Result[I].Nummer := Person.Number;
    if Vaterrolle then Result[I].AndererElternteil := Person.Mother
    else Result[I].AndererElternteil := Person.Father;
  end;
end;

procedure TAHW52DescendantMirrorSource.Schliesse(ANummer: Integer);
begin
  if ANummer = 0 then ;
end;

end.
