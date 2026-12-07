unit AHNFamilienblattBilder;

{-------------------------------------------------------------------------------
  AHNFamilienblattBilder (formerly Unit32) - TForm32, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit32.pas and the original resource
  Source\Projects_AhnenWin\Form32.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Forms, Controls, Grids, DB, Graphics,
  AHNGlobals, AHNHauptfenster, AHNDatenmodul;

type
  TForm32 = class(TForm)
  published
    Image1: TImage; //2F0
    Image2: TImage; //2F4
    Image3: TImage; //2F8
    Image4: TImage; //2FC
    Image5: TImage; //300
    Image6: TImage; //304
    Image7: TImage; //308
    Image8: TImage; //30C
    Image9: TImage; //310
    Image10: TImage; //314
    Image11: TImage; //318
    Image12: TImage; //31C
    Image13: TImage; //320
    Image14: TImage; //324
    Image15: TImage; //328
    Label1: TLabel; //32C
    Label2: TLabel; //330
    Label3: TLabel; //334
    procedure Image1DblClick(Sender: TObject); //0055985C
    procedure FormShow(Sender: TObject); //00558D50
  end;

var
  Form32: TForm32;

implementation

{$R ..\Forms\FamilienblattBilder.DFM}


{ The method bodies of this unit are reconstructed from the IDR
  listings, method by method. The bodies that are still missing are
  marked below; the address in the comment is the address of the
  original method in the AHNENWIN 5.1 binary. }

procedure TForm32.Image1DblClick(Sender: TObject);
var
  CopyLen: Integer;
begin
  CopyLen := 0;

  if Sender = Image1 then
  begin
    gBildPfad := gFeldText0;
    CopyLen := 1;
  end
  else if Sender = Image2 then
  begin
    gBildPfad := gFeldText2;
    CopyLen := 1;
  end
  else if Sender = Image3 then
  begin
    gBildPfad := gFeldText1;
    CopyLen := 1;
  end
  else if Sender = Image4 then
  begin
    gBildPfad := gFeldText3;
    CopyLen := 1;
  end
  else if Sender = Image5 then
  begin
    gBildPfad := gFeldText4;
    CopyLen := 1;
  end
  else if Sender = Image6 then
  begin
    gBildPfad := gFeldText5;
    CopyLen := 8;
  end
  else if Sender = Image7 then
  begin
    gBildPfad := gFeldText6;
    CopyLen := 8;
  end
  else if Sender = Image8 then
  begin
    gBildPfad := gFeldText7;
    CopyLen := 8;
  end
  else if Sender = Image9 then
  begin
    gBildPfad := gFeldText8;
    CopyLen := 8;
  end
  else if Sender = Image10 then
  begin
    gBildPfad := gFeldText9;
    CopyLen := 8;
  end
  else if Sender = Image11 then
  begin
    gBildPfad := gFeldText10;
    CopyLen := 15;
  end
  else if Sender = Image12 then
  begin
    gBildPfad := gFeldText11;
    CopyLen := 15;
  end
  else if Sender = Image13 then
  begin
    gBildPfad := gFeldText12;
    CopyLen := 15;
  end
  else if Sender = Image14 then
  begin
    gBildPfad := gFeldText13;
    CopyLen := 15;
  end
  else if Sender = Image15 then
  begin
    gBildPfad := gFeldText14;
    CopyLen := 15;
  end;

  if CopyLen > 0 then
    gStrTextWert1 := IntToStr(StrToInt(Copy(gStrTextWert114, 6, CopyLen)));

  Form1.FamblHTML;
  Form32.Hide;
end;

procedure TForm32.FormShow(Sender: TObject);
var
  i: Integer;
  sPath, sFile: string;
  Pattern: Integer;
  Imgs: array[1..15] of TImage;
  Graphic: TGraphic;
  W, H: Integer;
  Ratio: Double;
begin
  { Labels ausblenden }
  Label1.Visible := False;
  Label2.Visible := False;
  Label3.Visible := False;

  { Bilder leeren }
  Image1.Picture := nil;
  Image2.Picture := nil;
  Image3.Picture := nil;
  Image4.Picture := nil;
  Image5.Picture := nil;
  Image6.Picture := nil;
  Image7.Picture := nil;
  Image8.Picture := nil;
  Image9.Picture := nil;
  Image10.Picture := nil;
  Image11.Picture := nil;
  Image12.Picture := nil;
  Image13.Picture := nil;
  Image14.Picture := nil;
  Image15.Picture := nil;

  Imgs[1] := Image1;
  Imgs[2] := Image2;
  Imgs[3] := Image3;
  Imgs[4] := Image4;
  Imgs[5] := Image5;
  Imgs[6] := Image6;
  Imgs[7] := Image7;
  Imgs[8] := Image8;
  Imgs[9] := Image9;
  Imgs[10] := Image10;
  Imgs[11] := Image11;
  Imgs[12] := Image12;
  Imgs[13] := Image13;
  Imgs[14] := Image14;
  Imgs[15] := Image15;

  { Bildverzeichnis }
  sPath := gDatenPfad + 'Bilder/';

  { Tabelle öffnen }
  DataModule2.Table14.IndexName := 'namgeb';
  DataModule2.Table14.Open;
  DataModule2.Table14.IndexName := 'num';
  DataModule2.Table14.First;

  { Für jeden Bildsatz (61-65) }
  for i := 61 to 65 do
  begin
    Pattern := 0;
    sFile := '';
    if Trim(gStrTextWert114) <> '' then
    begin
      { Muster 1: einstellige Nummer an Position 6 }
      sFile := sPath + 'b' + IntToStr(StrToInt(Copy(gStrTextWert114, 6, 1))) + Char(i) + '.jpg';
      if FileExists(sFile) then
        Pattern := 1
      else
      begin
        sFile := '';
        if Length(gStrTextWert114) > 7 then
        begin
          { Muster 2: achsstellige Nummer an Position 6 }
          sFile := sPath + 'b' + IntToStr(StrToInt(Copy(gStrTextWert114, 6, 8))) + Char(i) + '.jpg';
          if FileExists(sFile) then
            Pattern := 2
          else
          begin
            sFile := '';
            if Length(gStrTextWert114) > 14 then
            begin
              { Muster 3: fünfzehnstellige Nummer an Position 6 }
              sFile := sPath + 'b' + IntToStr(StrToInt(Copy(gStrTextWert114, 6, 15))) + Char(i) + '.jpg';
              if FileExists(sFile) then
                Pattern := 3;
            end;
          end;
        end;
      end;
    end;

    if Pattern > 0 then
    begin
      case Pattern of
        1: Label1.Visible := True;
        2: Label2.Visible := True;
        3: Label3.Visible := True;
      end;

      { Bildindex: 1-5, 6-10 oder 11-15 je nach Muster }
      Imgs[1 + (i - 61) + (Pattern - 1) * 5].Picture.LoadFromFile(sFile);

      { Bild proportional zur Image-Höhe skalieren }
      Graphic := Imgs[1 + (i - 61) + (Pattern - 1) * 5].Picture.Graphic;
      H := Graphic.Height;
      Ratio := H / Imgs[1 + (i - 61) + (Pattern - 1) * 5].Height;
      W := Graphic.Width;
      Imgs[1 + (i - 61) + (Pattern - 1) * 5].Width := Round(W * Ratio);

      { Dateinamen im Globalen ablegen }
      case Pattern of
        1:
          case i of
            61: gFeldText0 := sFile;
            62: gFeldText2 := sFile;
            63: gFeldText1 := sFile;
            64: gFeldText3 := sFile;
            65: gFeldText4 := sFile;
          end;
        2:
          case i of
            61: gFeldText5 := sFile;
            62: gFeldText6 := sFile;
            63: gFeldText7 := sFile;
            64: gFeldText8 := sFile;
            65: gFeldText9 := sFile;
          end;
        3:
          case i of
            61: gFeldText10 := sFile;
            62: gFeldText11 := sFile;
            63: gFeldText12 := sFile;
            64: gFeldText13 := sFile;
            65: gFeldText14 := sFile;
          end;
      end;
    end;
  end;
end;


end.
