unit AHNFamilienblattBilder;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
  private
    FAusgabeZeilen: TDataSet;
    procedure SicherstellenDaten;
  public
    procedure BindeDaten(AAusgabeZeilen: TDataSet);
  published
    imgPersonenbild: TImage; //2F0
    imgGalerie: TImage; //2F4
    imgWert3: TImage; //2F8
    imgWert4: TImage; //2FC
    imgWert5: TImage; //300
    imgWert6: TImage; //304
    imgWert7: TImage; //308
    imgWert8: TImage; //30C
    imgWert9: TImage; //310
    imgWert10: TImage; //314
    imgWert11: TImage; //318
    imgWert12: TImage; //31C
    imgWert13: TImage; //320
    imgWert14: TImage; //324
    imgWert15: TImage; //328
    lblProband: TLabel; //32C
    lblVerbindung1: TLabel; //330
    lblVerbindung2: TLabel; //334
    procedure imgPersonenbildDblClick(Sender: TObject); //0055985C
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

procedure TForm32.BindeDaten(AAusgabeZeilen: TDataSet);
begin
  FAusgabeZeilen := AAusgabeZeilen;
end;

procedure TForm32.SicherstellenDaten;
begin
  if (FAusgabeZeilen = nil) and (DataModule2 <> nil) then
    BindeDaten(DataModule2.AusgabeZeilenDataSet);
end;

procedure TForm32.imgPersonenbildDblClick(Sender: TObject);
var
  CopyLen: Integer;
begin
  CopyLen := 0;

  if Sender = imgPersonenbild then
  begin
    gBildPfad := gFeldText0;
    CopyLen := 1;
  end
  else if Sender = imgGalerie then
  begin
    gBildPfad := gFeldText2;
    CopyLen := 1;
  end
  else if Sender = imgWert3 then
  begin
    gBildPfad := gFeldText1;
    CopyLen := 1;
  end
  else if Sender = imgWert4 then
  begin
    gBildPfad := gFeldText3;
    CopyLen := 1;
  end
  else if Sender = imgWert5 then
  begin
    gBildPfad := gFeldText4;
    CopyLen := 1;
  end
  else if Sender = imgWert6 then
  begin
    gBildPfad := gFeldText5;
    CopyLen := 8;
  end
  else if Sender = imgWert7 then
  begin
    gBildPfad := gFeldText6;
    CopyLen := 8;
  end
  else if Sender = imgWert8 then
  begin
    gBildPfad := gFeldText7;
    CopyLen := 8;
  end
  else if Sender = imgWert9 then
  begin
    gBildPfad := gFeldText8;
    CopyLen := 8;
  end
  else if Sender = imgWert10 then
  begin
    gBildPfad := gFeldText9;
    CopyLen := 8;
  end
  else if Sender = imgWert11 then
  begin
    gBildPfad := gFeldText10;
    CopyLen := 15;
  end
  else if Sender = imgWert12 then
  begin
    gBildPfad := gFeldText11;
    CopyLen := 15;
  end
  else if Sender = imgWert13 then
  begin
    gBildPfad := gFeldText12;
    CopyLen := 15;
  end
  else if Sender = imgWert14 then
  begin
    gBildPfad := gFeldText13;
    CopyLen := 15;
  end
  else if Sender = imgWert15 then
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
  SicherstellenDaten;
  { Labels ausblenden }
  lblProband.Visible := False;
  lblVerbindung1.Visible := False;
  lblVerbindung2.Visible := False;

  { Bilder leeren }
  imgPersonenbild.Picture := nil;
  imgGalerie.Picture := nil;
  imgWert3.Picture := nil;
  imgWert4.Picture := nil;
  imgWert5.Picture := nil;
  imgWert6.Picture := nil;
  imgWert7.Picture := nil;
  imgWert8.Picture := nil;
  imgWert9.Picture := nil;
  imgWert10.Picture := nil;
  imgWert11.Picture := nil;
  imgWert12.Picture := nil;
  imgWert13.Picture := nil;
  imgWert14.Picture := nil;
  imgWert15.Picture := nil;

  Imgs[1] := imgPersonenbild;
  Imgs[2] := imgGalerie;
  Imgs[3] := imgWert3;
  Imgs[4] := imgWert4;
  Imgs[5] := imgWert5;
  Imgs[6] := imgWert6;
  Imgs[7] := imgWert7;
  Imgs[8] := imgWert8;
  Imgs[9] := imgWert9;
  Imgs[10] := imgWert10;
  Imgs[11] := imgWert11;
  Imgs[12] := imgWert12;
  Imgs[13] := imgWert13;
  Imgs[14] := imgWert14;
  Imgs[15] := imgWert15;

  { Bildverzeichnis }
  sPath := gDatenPfad + 'Bilder/';

  { Tabelle öffnen }
  DataModule2.Sortiere(FAusgabeZeilen, soNameGeburt);
  FAusgabeZeilen.Open;
  DataModule2.Sortiere(FAusgabeZeilen, soNummer);
  FAusgabeZeilen.First;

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
        1: lblProband.Visible := True;
        2: lblVerbindung1.Visible := True;
        3: lblVerbindung2.Visible := True;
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
