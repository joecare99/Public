unit AHW52FaecherZeichnenTests;

{$mode objfpc}{$H+}

interface

uses fpcunit, testregistry;

type
  TFaecherZeichnenTests = class(TTestCase)
  published
    procedure ZeichnetPersonenUndIgnoriertJahreImAeusserstenRing;
    procedure ZeichnetProbandBeiEinerGeneration;
  end;

implementation

uses
  SysUtils, Graphics, AHNFaecherQuelle, AHNFaecherModell,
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
  Pixel: PByte;
begin
  Result := False;
  for Y := 0 to ABitmap.Height - 1 do
    for X := 0 to ABitmap.Width - 1 do
    begin
      Pixel := PByte(PtrUInt(ABitmap.ScanLine[Y]) + X * 3);
      if (Pixel[0] <> 255) or (Pixel[1] <> 255) or (Pixel[2] <> 255) then
        Exit(True);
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
  X, Y, Unterschiede: Integer;
  ZeileErstes, ZeileZweites: Pointer;
  PixelErstes, PixelZweites: PByte;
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
    Unterschiede := 0;
    for Y := 0 to Erstes.Height - 1 do
    begin
      ZeileErstes := Erstes.ScanLine[Y];
      ZeileZweites := Zweites.ScanLine[Y];
      for X := 0 to Erstes.Width - 1 do
      begin
        PixelErstes := PByte(PtrUInt(ZeileErstes) + X * 3);
        PixelZweites := PByte(PtrUInt(ZeileZweites) + X * 3);
        if (PixelErstes[0] <> PixelZweites[0]) or
          (PixelErstes[1] <> PixelZweites[1]) or
          (PixelErstes[2] <> PixelZweites[2]) then
          Inc(Unterschiede);
      end;
    end;
    AssertEquals('Aeusserster Ring zeigt keine Jahreszahlen', 0, Unterschiede);

    Personen[2].Name := 'Anderer Name';
    ZeichneFaecher(Zweites.Canvas, Zweites.Width, Zweites.Height, Personen, 3, 'Arial');
    Unterschiede := 0;
    for Y := 0 to Erstes.Height - 1 do
    begin
      ZeileErstes := Erstes.ScanLine[Y];
      ZeileZweites := Zweites.ScanLine[Y];
      for X := 0 to Erstes.Width - 1 do
      begin
        PixelErstes := PByte(PtrUInt(ZeileErstes) + X * 3);
        PixelZweites := PByte(PtrUInt(ZeileZweites) + X * 3);
        if (PixelErstes[0] <> PixelZweites[0]) or
          (PixelErstes[1] <> PixelZweites[1]) or
          (PixelErstes[2] <> PixelZweites[2]) then
          Inc(Unterschiede);
      end;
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

initialization
  RegisterTest(TFaecherZeichnenTests);

end.
