unit TestBilderGalerie;

{ W3 DUnit-Gates for the picture-gallery TFrame.
  Every test owns a fresh temporary directory and a real, generated JPEG;
  no BDE, productive data or external image fixture is used. }

interface

uses
  TestFramework, SysUtils, Classes, Windows, Forms, Controls, Graphics,
  ExtCtrls, JPEG, AHNBilderGalerie;

type
  TBilderGalerieTests = class(TTestCase)
  private
    FTemp: string;
    FBilder: string;
    FFrame: TBilderGalerieFrame;
    function BildSlot(ANummer: Integer): TImage;
    procedure ErzeugeJpeg(const AName: string; AFarbe: TColor);
    procedure LoescheTestOrdner;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestDfmControlsAndLayout;
    procedure TestLiestBilderInHistorischerSlotreihenfolge;
    procedure TestLeerePersonSetztSichtbarenZustandZurueck;
    procedure TestVerlassenLeertHistorischNurSlots2Bis25;
    procedure TestKlicksProtokollierenErsteUndZweiteAuswahl;
  end;

implementation

function TBilderGalerieTests.BildSlot(ANummer: Integer): TImage;
begin
  Result := FFrame.FindComponent('Image' + IntToStr(ANummer)) as TImage;
end;

procedure TBilderGalerieTests.ErzeugeJpeg(const AName: string; AFarbe: TColor);
var
  bitmap: TBitmap;
  jpeg: TJPEGImage;
begin
  bitmap := TBitmap.Create;
  jpeg := TJPEGImage.Create;
  try
    bitmap.Width := 12;
    bitmap.Height := 8;
    bitmap.Canvas.Brush.Color := AFarbe;
    bitmap.Canvas.FillRect(Rect(0, 0, bitmap.Width, bitmap.Height));
    jpeg.Assign(bitmap);
    jpeg.SaveToFile(FBilder + AName);
  finally
    jpeg.Free;
    bitmap.Free;
  end;
end;

procedure TBilderGalerieTests.LoescheTestOrdner;
var
  suche: TSearchRec;
  pfad: string;
begin
  if (FBilder <> '') and
     (SysUtils.FindFirst(FBilder + '*.*', faAnyFile, suche) = 0) then
  begin
    try
      repeat
        if (suche.Name <> '.') and (suche.Name <> '..') and
           ((suche.Attr and faDirectory) = 0) then
          SysUtils.DeleteFile(FBilder + suche.Name);
      until FindNext(suche) <> 0;
    finally
      SysUtils.FindClose(suche);
    end;
  end;
  if FBilder <> '' then
    RemoveDir(FBilder);
  if FTemp <> '' then
  begin
    pfad := ExcludeTrailingPathDelimiter(FTemp);
    RemoveDir(pfad);
  end;
end;

procedure TBilderGalerieTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FTemp := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHNWin_BilderFrame_' + IntToStr(GetTickCount) + '_' +
    IntToStr(GetCurrentThreadId) + '\';
  FBilder := FTemp + 'Bilder\';
  if not ForceDirectories(FBilder) then
    raise Exception.Create('Kann Galerie-Testverzeichnis nicht anlegen: ' + FBilder);
  FFrame := TBilderGalerieFrame.Create(nil);
end;

procedure TBilderGalerieTests.TearDown;
begin
  FFrame.Free;
  FFrame := nil;
  LoescheTestOrdner;
  inherited TearDown;
end;

procedure TBilderGalerieTests.TestDfmControlsAndLayout;
var
  i: Integer;
  bild: TImage;
begin
  CheckEquals('BilderGalerieFrame', FFrame.Name);
  CheckEquals(31, FFrame.ComponentCount, '25 Bilder + 6 Beschriftungen');
  for i := 2 to 26 do
  begin
    bild := BildSlot(i);
    Check(Assigned(bild), 'Image' + IntToStr(i) + ' aus DFM gestreamt');
    CheckEquals(89, bild.Width, 'Breite Image' + IntToStr(i));
    CheckEquals(97, bild.Height, 'Hoehe Image' + IntToStr(i));
    CheckTrue(bild.Proportional, 'Seitenverhaeltnis Image' + IntToStr(i));
    CheckTrue(bild.Stretch, 'Stretch Image' + IntToStr(i));
    Check(Assigned(bild.OnClick), 'OnClick Image' + IntToStr(i));
  end;
  Check(Assigned(FFrame.FindComponent('Label72')), 'Personenname vorhanden');
  Check(Assigned(FFrame.FindComponent('Label94')), 'Auswahl 2 vorhanden');
  Check(Assigned(FFrame.FindComponent('Label95')), 'Auswahlstatus vorhanden');
  Check(Assigned(FFrame.FindComponent('Label96')), 'Erster Pfad vorhanden');
  Check(Assigned(FFrame.FindComponent('Label97')), 'Zweiter Pfad vorhanden');
  Check(Assigned(FFrame.FindComponent('Label98')), 'Erste Auswahl vorhanden');
end;

procedure TBilderGalerieTests.TestLiestBilderInHistorischerSlotreihenfolge;
begin
  ErzeugeJpeg('b7a.jpg', clRed);
  ErzeugeJpeg('b7c.jpg', clGreen);
  ErzeugeJpeg('b7s.jpg', clBlue);
  ErzeugeJpeg('b7t.jpg', clYellow);
  FFrame.ZeigeBilder(FTemp, 7, 'CARE', 'Joe');

  CheckTrue(BildSlot(2).Visible, 'Buchstabe a in Image2');
  CheckEquals(FBilder + 'b7a.jpg', BildSlot(2).Hint);
  CheckTrue(BildSlot(3).Visible = False, 'fehlendes b bleibt unsichtbar');
  CheckTrue(BildSlot(4).Visible, 'Buchstabe c in Image4');
  CheckEquals(FBilder + 'b7c.jpg', BildSlot(4).Hint);
  CheckTrue(BildSlot(20).Visible, 'Buchstabe s in Image20');
  CheckEquals(FBilder + 'b7s.jpg', BildSlot(20).Hint);
  CheckTrue(BildSlot(21).Visible = False, 't ist ausserhalb des Original-Scans');
  CheckTrue(BildSlot(26).Visible, 'Image26 wird beim Eintritt nicht verborgen');
  CheckEquals('CARE Joe', FFrame.Label72.Caption);
  CheckTrue(BildSlot(2).Picture.Graphic is TJPEGImage);
end;

procedure TBilderGalerieTests.TestLeerePersonSetztSichtbarenZustandZurueck;
begin
  ErzeugeJpeg('b7a.jpg', clRed);
  FFrame.ZeigeBilder(FTemp, 7, 'CARE', 'Joe');
  FFrame.Label95.Caption := 'Auswahl bleibt';
  FFrame.ZeigeBilder(FTemp, 8, 'UTE', 'Comp');

  CheckFalse(BildSlot(2).Visible, 'kein Bild fuer Person 8');
  CheckEquals('', FFrame.Label98.Caption, 'erste Auswahl wird geloescht');
  CheckEquals('', FFrame.Label94.Caption, 'zweite Auswahl wird geloescht');
  CheckEquals('Auswahl bleibt', FFrame.Label95.Caption,
    'Label95 wird vom Original beim Eintritt nicht zurueckgesetzt');
  CheckEquals('UTE Comp', FFrame.Label72.Caption);
end;

procedure TBilderGalerieTests.TestVerlassenLeertHistorischNurSlots2Bis25;
begin
  ErzeugeJpeg('b7a.jpg', clRed);
  FFrame.ZeigeBilder(FTemp, 7, 'CARE', 'Joe');
  BildSlot(26).Picture.Assign(BildSlot(2).Picture);
  FFrame.BeimVerlassen;

  CheckFalse(Assigned(BildSlot(2).Picture.Graphic),
    'Image2-Picture wird freigegeben');
  Check(Assigned(BildSlot(26).Picture.Graphic),
    'Image26 bleibt wie im bisherigen Exit-Handler bestehen');
end;

procedure TBilderGalerieTests.TestKlicksProtokollierenErsteUndZweiteAuswahl;
begin
  BildSlot(2).Hint := FBilder + 'b7a.jpg';
  BildSlot(26).Hint := FBilder + 'b7z.jpg';
  BildSlot(2).OnClick(BildSlot(2));
  CheckEquals('ausgew' + #228 + 'hlt:', FFrame.Label95.Caption);
  CheckEquals('Bild 1', FFrame.Label98.Caption);
  CheckEquals(FBilder + 'b7a.jpg*2', FFrame.Label96.Caption);
  CheckEquals('', FFrame.Label94.Caption);

  BildSlot(26).OnClick(BildSlot(26));
  CheckEquals('Bild 25', FFrame.Label94.Caption);
  CheckEquals(FBilder + 'b7z.jpg*26', FFrame.Label97.Caption);

  BildSlot(3).Hint := FBilder + 'b7b.jpg';
  BildSlot(3).OnClick(BildSlot(3));
  CheckEquals('Bild 2', FFrame.Label94.Caption,
    'Folgeklick ersetzt die zweite Auswahl');
  CheckEquals(FBilder + 'b7b.jpg*3', FFrame.Label97.Caption);
end;

initialization
  RegisterTest(TBilderGalerieTests.Suite);

end.
