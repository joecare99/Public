unit AHW52FaecherZeichnenTests;

{$mode objfpc}{$H+}

interface

uses fpcunit, testregistry;

type
  TFaecherZeichnenTests = class(TTestCase)
  published
    procedure ZeichnetPersonenUndIgnoriertJahreImAeusserstenRing;
    procedure ZeichnetProbandBeiEinerGeneration;
    procedure ZeichnetUTF8UndSechsGenerationen;
  end;

implementation

uses
  SysUtils, Graphics, IntfGraphics, AHNFaecherQuelle, AHNFaecherModell,
  AHNFaecherZeichnen;

type
  TTestFaecherQuelle = class(TFaecherQuelle)
  public
    procedure Oeffne; override;
    function LesePerson(ANummer: Integer;
      out APerson: TFaecherPerson): Boolean; override;
  end;

function HatSichtbarePixel(ABitmap: TBitmap): Boolean;
var
  X, Y: Integer;
  Image: TLazIntfImage;
begin
  Result := False;
  Image := ABitmap.CreateIntfImage;
  try
    for Y := 0 to Image.Height - 1 do
      for X := 0 to Image.Width - 1 do
        if (Image.Colors[X, Y].Red <> $FFFF) or
           (Image.Colors[X, Y].Green <> $FFFF) or
           (Image.Colors[X, Y].Blue <> $FFFF) then
          Exit(True);
  finally
    Image.Free;
  end;
end;

procedure TTestFaecherQuelle.Oeffne;
begin
end;

function TTestFaecherQuelle.LesePerson(ANummer: Integer;
  out APerson: TFaecherPerson): Boolean;
begin
  Result := ANummer in [10, 20, 30, 40];
  if not Result then Exit;
  APerson := Default(TFaecherPerson);
  APerson.Nummer := ANummer;
  APerson.Vornamen := 'Anna';
  APerson.Geburtsjahr := '1920';
  APerson.Sterbejahr := '1995';
  APerson.Name := 'Name' + IntToStr(ANummer);
  case ANummer of
    10: begin APerson.Vater := 20; APerson.Mutter := 30; end;
    20: begin APerson.Vater := 40; APerson.Mutter := 99; end;
    30: APerson.Vater := 40;
  end;
end;

procedure TFaecherZeichnenTests.ZeichnetPersonenUndIgnoriertJahreImAeusserstenRing;
var
  Quelle: TTestFaecherQuelle;
  Personen: TFaecherPersonen;
  Erstes, Zweites: TBitmap;
  BildErstes, BildZweites: TLazIntfImage;
  X, Y, Unterschiede: Integer;
begin
  Quelle := TTestFaecherQuelle.Create;
  Erstes := TBitmap.Create;
  Zweites := TBitmap.Create;
  try
    Personen := ErmittleFaecher(Quelle, 10, 3);
    Erstes.PixelFormat := pf24bit;
    Erstes.SetSize(900, 640);
    Zweites.PixelFormat := pf24bit;
    Zweites.SetSize(Erstes.Width, Erstes.Height);
    ZeichneFaecher(Erstes.Canvas, Erstes.Width, Erstes.Height, Personen, 3, 'Arial');

    Personen[4].Geburtsjahr := '1800';
    Personen[4].Sterbejahr := '1890';
    ZeichneFaecher(Zweites.Canvas, Zweites.Width, Zweites.Height, Personen, 3, 'Arial');
    BildErstes := Erstes.CreateIntfImage;
    BildZweites := Zweites.CreateIntfImage;
    try
      Unterschiede := 0;
      for Y := 0 to BildErstes.Height - 1 do
        for X := 0 to BildErstes.Width - 1 do
          if (BildErstes.Colors[X, Y].Red <> BildZweites.Colors[X, Y].Red) or
             (BildErstes.Colors[X, Y].Green <> BildZweites.Colors[X, Y].Green) or
             (BildErstes.Colors[X, Y].Blue <> BildZweites.Colors[X, Y].Blue) then
            Inc(Unterschiede);
    finally
      BildZweites.Free;
      BildErstes.Free;
    end;
    AssertEquals('Aeusserster Ring zeigt keine Jahreszahlen', 0, Unterschiede);

    Personen[2].Name := 'Anderer Name';
    ZeichneFaecher(Zweites.Canvas, Zweites.Width, Zweites.Height, Personen, 3, 'Arial');
    BildErstes := Erstes.CreateIntfImage;
    BildZweites := Zweites.CreateIntfImage;
    try
      Unterschiede := 0;
      for Y := 0 to BildErstes.Height - 1 do
        for X := 0 to BildErstes.Width - 1 do
          if (BildErstes.Colors[X, Y].Red <> BildZweites.Colors[X, Y].Red) or
             (BildErstes.Colors[X, Y].Green <> BildZweites.Colors[X, Y].Green) or
             (BildErstes.Colors[X, Y].Blue <> BildZweites.Colors[X, Y].Blue) then
            Inc(Unterschiede);
    finally
      BildZweites.Free;
      BildErstes.Free;
    end;
    AssertTrue('Aenderung eines Personennamens muss sichtbar sein', Unterschiede > 0);
    AssertTrue('Das Diagramm muss sichtbare Grafik enthalten',
      HatSichtbarePixel(Erstes));
  finally
    Zweites.Free;
    Erstes.Free;
    Quelle.Free;
  end;
end;

procedure TFaecherZeichnenTests.ZeichnetProbandBeiEinerGeneration;
var
  Quelle: TTestFaecherQuelle;
  Personen: TFaecherPersonen;
  Bitmap: TBitmap;
begin
  Quelle := TTestFaecherQuelle.Create;
  Bitmap := TBitmap.Create;
  try
    Personen := ErmittleFaecher(Quelle, 10, 1);
    Bitmap.PixelFormat := pf24bit;
    Bitmap.SetSize(640, 480);
    ZeichneFaecher(Bitmap.Canvas, Bitmap.Width, Bitmap.Height, Personen, 1, 'Arial');
    AssertTrue('Der Proband muss auch ohne Ahnenring gezeichnet werden',
      HatSichtbarePixel(Bitmap));
  finally
    Bitmap.Free;
    Quelle.Free;
  end;
end;

function UnterschiedlichePixel(AErstes, AZweites: TBitmap): Integer;
var
  X, Y: Integer;
  BildErstes, BildZweites: TLazIntfImage;
begin
  Result := 0;
  BildErstes := AErstes.CreateIntfImage;
  BildZweites := AZweites.CreateIntfImage;
  try
    for Y := 0 to BildErstes.Height - 1 do
      for X := 0 to BildErstes.Width - 1 do
        if (BildErstes.Colors[X, Y].Red <> BildZweites.Colors[X, Y].Red) or
           (BildErstes.Colors[X, Y].Green <> BildZweites.Colors[X, Y].Green) or
           (BildErstes.Colors[X, Y].Blue <> BildZweites.Colors[X, Y].Blue) then
          Inc(Result);
  finally
    BildZweites.Free;
    BildErstes.Free;
  end;
end;

procedure TFaecherZeichnenTests.ZeichnetUTF8UndSechsGenerationen;
const
  Generationen = 6;
var
  Personen: TFaecherPersonen;
  Erstes, Zweites: TBitmap;
  I: Integer;
begin
  Personen := Default(TFaecherPersonen);
  SetLength(Personen, 1 shl Generationen);
  for I := 1 to High(Personen) do
  begin
    Personen[I].Nummer := I;
    Personen[I].Name := 'Langname' + IntToStr(I);
    Personen[I].Vornamen := 'Anna';
    Personen[I].Geburtsjahr := '1800';
    Personen[I].Sterbejahr := '1880';
  end;
  Personen[1].Vornamen := 'J'#195#182'rg';
  Personen[2].Name := 'M'#195#188'ller';
  Personen[4].Name := 'Sch'#195#182'n';
  Personen[32].Name := 'Aussen' + #195#188;
  Erstes := TBitmap.Create;
  Zweites := TBitmap.Create;
  try
    Erstes.PixelFormat := pf24bit;
    Erstes.SetSize(900, 640);
    Zweites.PixelFormat := pf24bit;
    Zweites.SetSize(Erstes.Width, Erstes.Height);
    ZeichneFaecher(Erstes.Canvas, Erstes.Width, Erstes.Height, Personen,
      Generationen, 'Arial');
    ZeichneFaecher(Zweites.Canvas, Zweites.Width, Zweites.Height, Personen,
      Generationen, 'Arial');
    Personen[32].Name := 'Geaendert';
    ZeichneFaecher(Zweites.Canvas, Zweites.Width, Zweites.Height, Personen,
      Generationen, 'Arial');
    AssertTrue('Aenderung eines Namens im aeusseren Ring muss sichtbar sein',
      UnterschiedlichePixel(Erstes, Zweites) > 0);
    AssertTrue('Das Diagramm muss sichtbare Grafik enthalten',
      HatSichtbarePixel(Erstes));
  finally
    Zweites.Free;
    Erstes.Free;
  end;
end;

initialization
  RegisterTest(TFaecherZeichnenTests);

end.
