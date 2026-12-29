unit AHW52GrafikTextRasterTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses fpcunit, testregistry;

type
  TGrafikTextRasterTests = class(TTestCase)
  published
    procedure TextVorbereitenUndWiederholtZeichnen;
    procedure FehlerBeiZuWenigenTextslots;
    procedure UTF8Formatierung;
    procedure PersonenfelderInZeichensitzung;
    procedure ZuordnungenVerwendenEigeneMarkierungen;
  end;

implementation

uses
  Classes, SysUtils, Graphics, AHNVerwandtschaftsLayout,
  AHNGrafikTextQuelle, AHNGrafikTextVorbereitung,
  AHNVerwandtschaftsPersonZeichner, AHNVerwandtschaftsFormat,
  AHNGrafikPersonenQuelle, AHNGrafikZeichnenSitzung, AHNVerwandtschaftsRaster;

type
  TTestQuelle = class(TGrafikTextQuelle)
  private
    FNummer: Integer;
  public
    procedure Standardindex; override;
    procedure Positioniere(ANummer: Integer); override;
    procedure ErstelleTexte(APartner: Integer; const AModus: AnsiString;
      AReligion, ABeruf, AHausname: Boolean; AZeilen: TStrings); override;
  end;
  TPersonenQuelle = class(TGrafikPersonenQuelle)
  public
    procedure Positioniere(ANummer: Integer); override;
    function Name: AnsiString; override;
    function Vornamen: AnsiString; override;
  end;

procedure TPersonenQuelle.Positioniere(ANummer: Integer);
begin
  if ANummer = 0 then ;
end;

function TPersonenQuelle.Name: AnsiString;
begin
  Result := 'Test';
end;

function TPersonenQuelle.Vornamen: AnsiString;
begin
  Result := 'Person';
end;

procedure TTestQuelle.Standardindex;
begin
end;

procedure TTestQuelle.Positioniere(ANummer: Integer);
begin
  FNummer := ANummer;
end;

procedure TTestQuelle.ErstelleTexte(APartner: Integer;
  const AModus: AnsiString; AReligion, ABeruf, AHausname: Boolean;
  AZeilen: TStrings);
begin
  if (APartner = 0) and (AModus = '') and (not AReligion) and
     (not ABeruf) and (not AHausname) then ;
  AZeilen.Clear;
  AZeilen.Add('Person' + IntToStr(FNummer) + '#');
  AZeilen.Add('geboren 1900');
end;

procedure TGrafikTextRasterTests.TextVorbereitenUndWiederholtZeichnen;
var
  Raster: ^TChartRows;
  Texte: TChartTexts;
  Slots: array[0..19] of AnsiString;
  Optionen: TGrafikTextVorbereitungsOptionen;
  Masse: TGrafikPersonMasse;
  Person: TChartPerson;
  Quelle: TTestQuelle;
  Bild: TBitmap;
  Anzahl, Maximum: Integer;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(Raster^), 0);
  Quelle := TTestQuelle.Create;
  Bild := TBitmap.Create;
  try
    Bild.SetSize(300, 160);
    Bild.Canvas.Brush.Color := clWhite;
    Bild.Canvas.FillRect(0, 0, Bild.Width, Bild.Height);
    Raster^[1][0] := 20;
    Raster^[1][1] := 30;
    Raster^[1][2] := 1;
    Raster^[1][3] := 11;
    Raster^[2][2] := 2;
    Raster^[2][3] := 22;
    Person := Default(TChartPerson);
    Person.Geschlecht := 'M';
    Optionen := Default(TGrafikTextVorbereitungsOptionen);
    Optionen.Modus := 'Vorgr1';
    Optionen.Schrift := 'Arial';
    Optionen.Breite := 200;
    Optionen.Skala := 1;
    Optionen.Folgezeilen := 19;
    Anzahl := 0;
    Maximum := 0;
    Texte := nil;
    Slots[0] := '';
    FillChar(Slots, SizeOf(Slots), 0);
    BereiteVorfahrenTexteVor(Raster^, Texte, Quelle, Bild.Canvas, Optionen,
      Slots, Anzahl, Maximum);
    AssertEquals(10000, Length(Texte));
    AssertEquals('Person11#', string(Texte[1][0]));
    AssertEquals('Person22#', string(Texte[2][0]));
    AssertEquals('geboren 1900', string(Texte[1][1]));
    Masse := Default(TGrafikPersonMasse);
    Masse.BoxBreite := 200;
    Masse.Textzeilen := 2;
    Masse.Zeilenhoehe := 20;
    Masse.Skala := 1;
    ZeichneVorfahrenPerson(Bild.Canvas, Raster^, 1, Texte, Person, Masse);
    ZeichneNachfahrenPerson(Bild.Canvas, Raster^, 1, Texte, Person, Masse);
    AssertEquals('Person11#', string(Texte[1][0]));
    AssertTrue('Box wurde gezeichnet',
      ColorToRGB(Bild.Canvas.Pixels[20, 30]) <> ColorToRGB(clWhite));
    AssertEquals(11, Raster^[1][3]);
    AssertEquals(22, Raster^[2][3]);
  finally
    Bild.Free;
    Quelle.Free;
    Dispose(Raster);
  end;
end;

procedure TGrafikTextRasterTests.FehlerBeiZuWenigenTextslots;
var
  Raster: ^TChartRows;
  Texte: TChartTexts;
  Slots: array[0..1] of AnsiString;
  Optionen: TGrafikTextVorbereitungsOptionen;
  Anzahl, Maximum: Integer;
  Abgewiesen: Boolean;
begin
  New(Raster);
  try
    Optionen := Default(TGrafikTextVorbereitungsOptionen);
    Anzahl := 0;
    Maximum := 0;
    Abgewiesen := False;
    Texte := nil;
    Slots[0] := '';
    FillChar(Slots, SizeOf(Slots), 0);
    try
      BereiteVorfahrenTexteVor(Raster^, Texte, nil, nil, Optionen,
        Slots, Anzahl, Maximum);
    except
      on E: EArgumentException do Abgewiesen := True;
    end;
    AssertTrue(Abgewiesen);
  finally
    Dispose(Raster);
  end;
end;

procedure TGrafikTextRasterTests.UTF8Formatierung;
var
  Text, ID: AnsiString;
begin
  Text := '';
  GrafikGrossbuchstaben('Müller à', Text);
  AssertEquals('MÜLLER À', string(Text));
  AssertEquals('à Müller x',
    string(GrafikSichtbarerName('à'#1' Müller'#2' x')));
  ID := StringOfChar(AnsiChar('X'), 80) + UTF8String('ä');
  AssertEquals('ID: ' + string(ID),
    string(GrafikVorfahrenKennung(1, ID, 0, 0, 0, False, False, True)));
end;

procedure TGrafikTextRasterTests.PersonenfelderInZeichensitzung;
var
  Zustand: TGrafikZeichnenZustand;
  Grenzen: TGrafikScrollGrenzen;
  Quelle: TPersonenQuelle;
  Bild: TBitmap;
  Modus: Integer;
begin
  Zustand := Default(TGrafikZeichnenZustand);
  New(Zustand.RasterA);
  New(Zustand.RasterB);
  FillChar(Zustand.RasterA^, SizeOf(TChartRows), 0);
  FillChar(Zustand.RasterB^, SizeOf(TChartRows), 0);
  SetLength(Zustand.Personen, 10000);
  SetLength(Zustand.Texte, 10000);
  Quelle := TPersonenQuelle.Create;
  Bild := TBitmap.Create;
  try
    Bild.SetSize(400, 250);
    Zustand.RasterA^[1][0] := 1;
    Zustand.RasterA^[1][1] := 1;
    Zustand.RasterA^[1][2] := 1;
    Zustand.RasterA^[1][3] := 1;
    Zustand.RasterA^[1][5] := 1;
    Zustand.Personen[1].ID := StringOfChar(AnsiChar('I'), 90) + UTF8String('ä');
    Zustand.Personen[1].Geschlecht := 'M';
    Zustand.Texte[1][0] := 'Person#';
    Zustand.Masse.BoxBreite := 120;
    Zustand.Masse.Textzeilen := 1;
    Zustand.Masse.Zeilenhoehe := 20;
    Zustand.Masse.RandX := 20;
    Zustand.Masse.RandY := 30;
    Zustand.GrafikSkala := 1;
    Zustand.Skala := 1;
    Zustand.Generationen := 1;
    Zustand.Anzahl := 2;
    Zustand.MitID := True;
    for Modus := 0 to 3 do
    begin
      Bild.Canvas.Brush.Color := clWhite;
      Bild.Canvas.FillRect(0, 0, Bild.Width, Bild.Height);
      ZeichneGrafikSitzung(Bild.Canvas, Quelle, Modus < 2,
        Odd(Modus), True, Zustand, Grenzen);
      AssertEquals('M', string(Zustand.Personen[1].Geschlecht));
      AssertEquals('Person#', string(Zustand.Texte[1][0]));
      AssertEquals(StringOfChar(AnsiChar('I'), 90) + UTF8String('ä'),
        string(Zustand.Personen[1].ID));
    end;
  finally
    Bild.Free;
    Quelle.Free;
    Dispose(Zustand.RasterB);
    Dispose(Zustand.RasterA);
  end;
end;

procedure TGrafikTextRasterTests.ZuordnungenVerwendenEigeneMarkierungen;
var
  Raster: ^TChartRows;
  Personen: TChartPersons;
begin
  New(Raster);
  FillChar(Raster^, SizeOf(TChartRows), 0);
  Personen := nil;
  SetLength(Personen, 10000);
  try
    Raster^[1][2] := 1;
    Raster^[1][3] := 10;
    Raster^[2][2] := 2;
    Raster^[2][3] := 20;
    Raster^[2][7] := 10;
    OrdneNachfahrenElternZu(Raster^, Personen, 1);
    AssertEquals(1, Raster^[2][7]);
    AssertTrue(Personen[2].VaterZuordnung);
    Raster^[1][3] := 1;
    OrdneNachfahrenElternZu(Raster^, Personen, 1);
    AssertEquals(1, Raster^[2][7]);
  finally
    Dispose(Raster);
  end;
end;

initialization
  RegisterTest(TGrafikTextRasterTests);

end.
