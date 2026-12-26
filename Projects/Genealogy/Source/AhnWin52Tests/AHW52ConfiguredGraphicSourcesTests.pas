unit AHW52ConfiguredGraphicSourcesTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TConfiguredGraphicSourcesTests = class(TTestCase)
  published
    procedure AdapterenLesenUnveraenderlichenSnapshot;
    procedure NachfahrenquellenFilternUndLiefernBeziehungen;
    procedure GrafikquellenVerwendenPersonenbilder;
    procedure GrafikZeichnetBilddaten;
  end;

implementation

uses SysUtils, Classes, AHW52GraphicSnapshot, AHW52ConfiguredGraphicSources,
  AHNGrafikTextQuelle, AHNGrafikPersonenQuelle, AHNNachfahrenGrafikQuelle,
  AHNVorfahrenGrafikQuelle, AHNFaecherQuelle, AHNVerwandtschaftsFormat,
  AHW52PicturesViewModel, AHW52PictureGalleryContracts,
  Graphics, FPImage, FPWriteJPEG, AHNVerwandtschaftsLayout,
  AHNVerwandtschaftsPersonZeichner;

type
  TTestPictures = class(TInterfacedObject, IAHW52PicturesViewModel)
    Count: Integer;
    function LoadPersonPictures(APersonNumber: LongInt): TAHW52PictureImages;
  end;

  TTestBild = class(TInterfacedObject, IAHNGrafikBild)
    Data: TBytes;
    function Laden: TBytes;
  end;

  TTestSnapshot = class(TInterfacedObject, IAHW52GraphicSnapshot)
  private
    FPeople: TAHW52GraphicPeople;
    FMarriages: TAHW52GraphicMarriages;
  public
    constructor Create;
    function PersonByNumber(ANumber: LongInt;
      out APerson: TAHW52GraphicPerson): Boolean;
    function PersonCount: Integer;
    function PersonAt(AIndex: Integer): TAHW52GraphicPerson;
    function MarriagesFor(ANumber: LongInt): TAHW52GraphicMarriages;
    function ChildrenFor(ANumber: LongInt;
      AAsFather: Boolean): TAHW52GraphicNumbers;
  end;

function TTestPictures.LoadPersonPictures(
  APersonNumber: LongInt): TAHW52PictureImages;
begin
  Inc(Count);
  Result := nil;
  if APersonNumber = 3 then Exit;
  SetLength(Result, 2);
  Result[0].Slot := 3;
  SetLength(Result[0].Content, 1);
  Result[0].Content[0] := 99;
  Result[1].Slot := 2;
  SetLength(Result[1].Content, 1);
  Result[1].Content[0] := APersonNumber;
  if APersonNumber = 2 then Result[1].ErrorMessage := 'invalid';
end;

function TTestBild.Laden: TBytes;
begin
  Result := Data;
end;

procedure TConfiguredGraphicSourcesTests.GrafikZeichnetBilddaten;
var
  Image: TFPMemoryImage;
  Writer: TFPWriterJPEG;
  Stream: TMemoryStream;
  CanvasImage: TBitmap;
  Raster: ^TChartRows;
  Texts: TChartTexts;
  Person: TChartPerson;
  Mass: TGrafikPersonMasse;
  Color: TFPColor;
  Bild: TTestBild;
  X, Y: Integer;
begin
  Image := TFPMemoryImage.Create(4, 4);
  Writer := TFPWriterJPEG.Create;
  Stream := TMemoryStream.Create;
  CanvasImage := TBitmap.Create;
  New(Raster);
  try
    Color.Red := $FFFF;
    Color.Green := 0;
    Color.Blue := 0;
    Color.Alpha := $FFFF;
    for X := 0 to 3 do
      for Y := 0 to 3 do Image.Colors[X, Y] := Color;
    Image.SaveToStream(Stream, Writer);
    Person := Default(TChartPerson);
    Bild := TTestBild.Create;
    Person.Bild := Bild;
    SetLength(Bild.Data, Stream.Size);
    Stream.Position := 0;
    Stream.ReadBuffer(Bild.Data[0], Length(Bild.Data));
    FillChar(Raster^, SizeOf(Raster^), 0);
    SetLength(Texts, 1);
    Mass := Default(TGrafikPersonMasse);
    Mass.MitBild := True;
    Mass.Skala := 1;
    Mass.BoxBreite := 50;
    Mass.Textzeilen := 1;
    Mass.Zeilenhoehe := 20;
    CanvasImage.SetSize(60, 60);
    CanvasImage.Canvas.Brush.Color := clWhite;
    CanvasImage.Canvas.FillRect(0, 0, 60, 60);
    ZeichneVorfahrenPerson(CanvasImage.Canvas, Raster^, 0, Texts, Person, Mass);
    AssertTrue('The portrait must be drawn from its JPEG bytes.',
      ColorToRGB(CanvasImage.Canvas.Pixels[10, 10]) <> ColorToRGB(clWhite));
    SetLength(Bild.Data, 2);
    Bild.Data[0] := $FF;
    Bild.Data[1] := $D8;
    ZeichneVorfahrenPerson(CanvasImage.Canvas, Raster^, 0, Texts, Person, Mass);
  finally
    Dispose(Raster);
    CanvasImage.Free;
    Stream.Free;
    Writer.Free;
    Image.Free;
  end;
end;

procedure TConfiguredGraphicSourcesTests.GrafikquellenVerwendenPersonenbilder;
var
  Snapshot: IAHW52GraphicSnapshot;
  Pictures: IAHW52PicturesViewModel;
  Ancestor: TAHW52AncestorGraphicSource;
  Descendant: TAHW52DescendantGraphicSource;
  Bytes: TBytes;
  PictureObject: TTestPictures;
  Handle: IAHNGrafikBild;
begin
  Snapshot := TTestSnapshot.Create;
  PictureObject := TTestPictures.Create;
  Pictures := PictureObject;
  Ancestor := TAHW52AncestorGraphicSource.Create(Snapshot, Pictures);
  Descendant := TAHW52DescendantGraphicSource.Create(Snapshot, Pictures);
  try
    Handle := Ancestor.Bild(1);
    AssertEquals(0, PictureObject.Count);
    Bytes := Handle.Laden;
    AssertEquals(1, Length(Bytes));
    AssertEquals(1, Integer(Bytes[0]));
    Bytes := Descendant.Bild(1).Laden;
    AssertEquals(1, Length(Bytes));
    AssertEquals(1, Integer(Bytes[0]));
    AssertEquals(0, Length(Ancestor.Bild(2).Laden));
    AssertEquals(0, Length(Descendant.Bild(3).Laden));
  finally
    Ancestor.Free;
    Descendant.Free;
  end;
end;

constructor TTestSnapshot.Create;
begin
  inherited Create;
  SetLength(FPeople, 3);
  FPeople[0] := Default(TAHW52GraphicPerson);
  FPeople[0].Number := 1;
  FPeople[0].Surname := 'Müller';
  FPeople[0].GivenNames := 'Anna';
  FPeople[0].Birth.Year := '1900';
  FPeople[0].Birth.Place := 'Köln';
  FPeople[0].Gender := 'W';
  FPeople[0].Mother := 3;
  FPeople[1] := Default(TAHW52GraphicPerson);
  FPeople[1].Number := 2;
  FPeople[1].Father := 3;
  FPeople[1].Mother := 1;
  FPeople[1].Gender := 'M';
  FPeople[1].Birth.Year := '1920';
  FPeople[2] := Default(TAHW52GraphicPerson);
  FPeople[2].Number := 3;
  FPeople[2].Surname := 'Lang';
  FPeople[2].GivenNames := 'Karl';
  FPeople[2].Gender := 'M';
  SetLength(FMarriages, 1);
  FMarriages[0] := Default(TAHW52GraphicMarriage);
  FMarriages[0].OwnerNumber := 1;
  FMarriages[0].PartnerNumber := 3;
  FMarriages[0].Kind := 'Eheschliessung';
  FMarriages[0].Civil.Year := '1910';
end;

function TTestSnapshot.PersonByNumber(ANumber: LongInt;
  out APerson: TAHW52GraphicPerson): Boolean;
var
  I: Integer;
begin
  for I := 0 to High(FPeople) do
    if FPeople[I].Number = ANumber then
    begin
      APerson := FPeople[I];
      Exit(True);
    end;
  APerson := Default(TAHW52GraphicPerson);
  Result := False;
end;

function TTestSnapshot.PersonCount: Integer;
begin
  Result := Length(FPeople);
end;

function TTestSnapshot.PersonAt(AIndex: Integer): TAHW52GraphicPerson;
begin
  Result := FPeople[AIndex];
end;

function TTestSnapshot.MarriagesFor(
  ANumber: LongInt): TAHW52GraphicMarriages;
var
  I, Count: Integer;
begin
  Result := nil;
  Count := 0;
  for I := 0 to High(FMarriages) do
    if FMarriages[I].OwnerNumber = ANumber then
    begin
      SetLength(Result, Count + 1);
      Result[Count] := FMarriages[I];
      Inc(Count);
    end;
end;

function TTestSnapshot.ChildrenFor(ANumber: LongInt;
  AAsFather: Boolean): TAHW52GraphicNumbers;
var
  I, Count: Integer;
begin
  Result := nil;
  Count := 0;
  for I := 0 to High(FPeople) do
    if ((AAsFather and (FPeople[I].Father = ANumber)) or
        (not AAsFather and (FPeople[I].Mother = ANumber))) then
    begin
      SetLength(Result, Count + 1);
      Result[Count] := FPeople[I].Number;
      Inc(Count);
    end;
end;

procedure TConfiguredGraphicSourcesTests.AdapterenLesenUnveraenderlichenSnapshot;
var
  Snapshot: IAHW52GraphicSnapshot;
  TextQuelle: TAHW52GraphicTextSource;
  PersonQuelle: TAHW52GraphicPersonSource;
  FaecherQuelle: TAHW52FanGraphicSource;
  Zeilen: TStringList;
  Person: TFaecherPerson;
begin
  Snapshot := TTestSnapshot.Create;
  TextQuelle := TAHW52GraphicTextSource.Create(Snapshot);
  PersonQuelle := TAHW52GraphicPersonSource.Create(Snapshot);
  FaecherQuelle := TAHW52FanGraphicSource.Create(Snapshot);
  Zeilen := TStringList.Create;
  try
    TextQuelle.Positioniere(1);
    TextQuelle.ErstelleTexte(0, 'Nachgr1', False, False, False, Zeilen);
    AssertTrue(Pos('Müller', Zeilen[0]) > 0);
    AssertTrue(Pos('1900', Zeilen[1]) > 0);
    PersonQuelle.Positioniere(1);
    AssertEquals('Müller', string(PersonQuelle.Name));
    AssertEquals('Anna', string(PersonQuelle.Vornamen));
    AssertTrue(FaecherQuelle.LesePerson(1, Person));
    AssertEquals('1900', string(Person.Geburtsjahr));
    AssertEquals(3, Person.Mutter);
  finally
    Zeilen.Free;
    FaecherQuelle.Free;
    PersonQuelle.Free;
    TextQuelle.Free;
    Snapshot := nil;
  end;
end;

procedure TConfiguredGraphicSourcesTests.NachfahrenquellenFilternUndLiefernBeziehungen;
var
  Snapshot: IAHW52GraphicSnapshot;
  Quelle: TAHW52DescendantGraphicSource;
  VorfahrenQuelle: TAHW52AncestorGraphicSource;
  Kinder: TGrafikKinder;
  Direkt: TGrafikKindListe;
  Person: TGrafikPersonStammdaten;
begin
  Snapshot := TTestSnapshot.Create;
  Quelle := TAHW52DescendantGraphicSource.Create(Snapshot, nil);
  VorfahrenQuelle := TAHW52AncestorGraphicSource.Create(Snapshot, nil);
  try
    AssertTrue(Quelle.PruefeStart(1, 1950));
    AssertTrue(Quelle.Positioniere(2));
    AssertFalse(Quelle.PruefeStart(2, 1910));
    AssertTrue(Quelle.StarteVerbindungen(1));
    AssertTrue(Quelle.VerbindungAktiv(1));
    AssertEquals(3, Quelle.Partnernummer);
    Quelle.NaechsteVerbindung;
    AssertFalse(Quelle.VerbindungAktiv(1));
    Kinder := Quelle.KinderZuPartner(1, 'W');
    AssertEquals(1, Length(Kinder));
    AssertEquals(2, Kinder[0].Nummer);
    AssertEquals(3, Kinder[0].AndererElternteil);
    Direkt := Quelle.DirekteKinder(3);
    AssertEquals(2, Length(Direkt));
    Quelle.PruefeStart(1, 0);
    AssertTrue(Quelle.Positioniere(2));
    Person := Quelle.AktuellePerson;
    AssertEquals(3, Person.Vater);
    VorfahrenQuelle.Positioniere(1);
    Person := VorfahrenQuelle.AktuellePerson;
    AssertEquals('W', string(Person.Geschlecht));
  finally
    VorfahrenQuelle.Free;
    Quelle.Free;
    Snapshot := nil;
  end;
end;

initialization
  RegisterTest(TConfiguredGraphicSourcesTests);
end.
