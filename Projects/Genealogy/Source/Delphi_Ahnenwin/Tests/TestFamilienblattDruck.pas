unit TestFamilienblattDruck;

interface

implementation

uses
  Windows, SysUtils, Classes, Graphics, JPEG, Forms, Controls, ExtCtrls, StrUtils,
  TestFramework, AHNFamilienblattDruckDienst, AHNDruckvorschau,
  AHNZentralerBericht, AHNGlobals, AHNFamilienblattVorschauSeiten;

var
  PdfDateiZaehler: Integer;

function NeuePdfDatei: string;
var
  Verzeichnis: string;
begin
  Verzeichnis := GetEnvironmentVariable('TEMP');
  if Verzeichnis = '' then
    Verzeichnis := GetCurrentDir;
  repeat
    Inc(PdfDateiZaehler);
    Result := IncludeTrailingPathDelimiter(Verzeichnis) +
      'ahnwin_familienblatt_' + IntToStr(GetCurrentProcessId) + '_' +
      IntToStr(PdfDateiZaehler) + '.pdf';
  until not FileExists(Result);
end;

function AnzahlTreffer(const AText, AMuster: string): Integer;
var
  position: Integer;
begin
  Result := 0;
  position := Pos(AMuster, AText);
  while position > 0 do
  begin
    Inc(Result);
    position := PosEx(AMuster, AText, position + Length(AMuster));
  end;
end;

type
  TFamilienblattDatenProbe = class(TInterfacedObject,
    IFamilienblattDruckDaten)
  public
    Ablauf: string;
    Anzahl: Integer;
    procedure BereiteQuellenVor;
    function PersonenAnzahl: Integer;
  end;

  TFamilienblattAnsichtProbe = class(TInterfacedObject,
    IFamilienblattDruckAnsicht)
  public
    Ablauf: string;
    DialogOK: Boolean;
    procedure SetzeDruckkontext;
    procedure SpeicherePerson;
    procedure ZeigeKeineDaten;
    procedure AktivierePersonenregister;
    procedure SetzeBerichtstitel;
    function ZeigeParameter: Boolean;
    procedure BereiteBerichtVor;
    procedure BereiteVorschauVor;
    procedure FinalisiereBerichtlayout;
    procedure LadeBilder;
  end;

  TFamilienblattDruckTests = class(TTestCase)
  private
    FDatenObjekt: TFamilienblattDatenProbe;
    FDaten: IFamilienblattDruckDaten;
    FAnsichtObjekt: TFamilienblattAnsichtProbe;
    FAnsicht: IFamilienblattDruckAnsicht;
    FDienst: TFamilienblattDruckDienst;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure BestaetigungBereitetBerichtUndVorschauInReihenfolgeVor;
    procedure DialogabbruchUnterbindetBerichtUndBilder;
    procedure FehlendePersonenUnterbindenDenDialog;
    procedure FamilienblattVorschauRendertUndNavigiertMehrereSeiten;
    procedure FamilienblattPDFEnthaeltVektorseiten;
    procedure FamilienblattBewahrtMemoZeilenumbrueche;
    procedure FamilienblattZeigtUndExportiertBild;
  end;

procedure TFamilienblattDatenProbe.BereiteQuellenVor;
begin
  Ablauf := Ablauf + 'Quellen;';
end;

function TFamilienblattDatenProbe.PersonenAnzahl: Integer;
begin
  Ablauf := Ablauf + 'Anzahl;';
  Result := Anzahl;
end;

procedure TFamilienblattAnsichtProbe.SetzeDruckkontext;
begin
  Ablauf := Ablauf + 'Kontext;';
end;

procedure TFamilienblattAnsichtProbe.SpeicherePerson;
begin
  Ablauf := Ablauf + 'Speichern;';
end;

procedure TFamilienblattAnsichtProbe.ZeigeKeineDaten;
begin
  Ablauf := Ablauf + 'KeineDaten;';
end;

procedure TFamilienblattAnsichtProbe.AktivierePersonenregister;
begin
  Ablauf := Ablauf + 'Register;';
end;

procedure TFamilienblattAnsichtProbe.SetzeBerichtstitel;
begin
  Ablauf := Ablauf + 'Titel;';
end;

function TFamilienblattAnsichtProbe.ZeigeParameter: Boolean;
begin
  Ablauf := Ablauf + 'Dialog;';
  Result := DialogOK;
end;

procedure TFamilienblattAnsichtProbe.BereiteBerichtVor;
begin
  Ablauf := Ablauf + 'Bericht;';
end;

procedure TFamilienblattAnsichtProbe.BereiteVorschauVor;
begin
  Ablauf := Ablauf + 'Vorschau;';
end;

procedure TFamilienblattAnsichtProbe.FinalisiereBerichtlayout;
begin
  Ablauf := Ablauf + 'Layout;';
end;

procedure TFamilienblattAnsichtProbe.LadeBilder;
begin
  Ablauf := Ablauf + 'Bilder;';
end;

procedure TFamilienblattDruckTests.SetUp;
begin
  inherited SetUp;
  FDatenObjekt := TFamilienblattDatenProbe.Create;
  FDaten := FDatenObjekt;
  FAnsichtObjekt := TFamilienblattAnsichtProbe.Create;
  FAnsicht := FAnsichtObjekt;
  FDatenObjekt.Anzahl := 8;
  FAnsichtObjekt.DialogOK := True;
  FDienst := TFamilienblattDruckDienst.Create(FDaten, FAnsicht);
end;

procedure TFamilienblattDruckTests.TearDown;
begin
  FDienst.Free;
  FAnsicht := nil;
  FDaten := nil;
  FAnsichtObjekt := nil;
  FDatenObjekt := nil;
  inherited TearDown;
end;

procedure TFamilienblattDruckTests.BestaetigungBereitetBerichtUndVorschauInReihenfolgeVor;
begin
  Check(FDienst.Ausfuehren = fbdeVorschauVorbereitet);
  CheckEquals('Kontext;Speichern;Register;Titel;Dialog;Bericht;Layout;Bilder;Vorschau;',
    FAnsichtObjekt.Ablauf);
  CheckEquals('Quellen;Anzahl;', FDatenObjekt.Ablauf);
end;

procedure TFamilienblattDruckTests.DialogabbruchUnterbindetBerichtUndBilder;
begin
  FAnsichtObjekt.DialogOK := False;
  Check(FDienst.Ausfuehren = fbdeAbgebrochen);
  CheckEquals('Kontext;Speichern;Register;Titel;Dialog;', FAnsichtObjekt.Ablauf);
end;

procedure TFamilienblattDruckTests.FehlendePersonenUnterbindenDenDialog;
begin
  FDatenObjekt.Anzahl := 1;
  Check(FDienst.Ausfuehren = fbdeKeineDaten);
  CheckEquals('Kontext;Speichern;KeineDaten;', FAnsichtObjekt.Ablauf);
  CheckEquals('Quellen;Anzahl;', FDatenObjekt.Ablauf);
end;

procedure TFamilienblattDruckTests.FamilienblattVorschauRendertUndNavigiertMehrereSeiten;
var
  Bericht: TForm15;
  Vorschau, alteVorschau: TForm16;
  alterBericht: TForm15;
  alteSeitenzahl, i: Integer;
  zeilen: TStringList;
  bild: TImage;
begin
  Bericht := nil;
  Vorschau := nil;
  alterBericht := Form15;
  alteVorschau := Form16;
  alteSeitenzahl := gSeitenZahl;
  zeilen := TStringList.Create;
  try
    for i := 1 to 150 do
      zeilen.Add('Synthetic family-sheet row ' + IntToStr(i) +
        ' with enough text to exercise wrapping and pagination.');
    Bericht := TForm15.Create(nil);
    Vorschau := TForm16.Create(nil);
    Form15 := Bericht;
    Form16 := Vorschau;
    Bericht.qrlWert1.Caption := 'Synthetic family sheet';
    Bericht.qrlWert2.Caption := 'Renderer integration test';
    Bericht.qrmWert1.Lines.Assign(zeilen);

    Vorschau.BereiteFamilienblattVorschauVor;

    Check(Vorschau.FamilienblattVorschauAktiv);
    Check(Vorschau.FamilienblattSeitenzahl > 1);
    CheckEquals(1, Vorschau.QRPreview1.PageNumber);
    Check(Pos('Seite 1 von ' +
      IntToStr(Vorschau.FamilienblattSeitenzahl),
      Vorschau.lblWert2.Caption) > 0);
    bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    Check(bild <> nil);
    Check(bild.Picture.Graphic is TBitmap);
    CheckEquals(794, bild.Picture.Bitmap.Width);
    CheckEquals(1123, bild.Picture.Bitmap.Height);

    Vorschau.SpinEdit1.Value := 70;
    Vorschau.SpinEdit1Change(nil);
    CheckEquals((794 * 70) div 100, bild.Width);
    Vorschau.btnA3Click(nil);
    CheckEquals('A 4', Vorschau.btnA3.Caption);
    CheckEquals(1123, bild.Picture.Bitmap.Width);
    CheckEquals(1587, bild.Picture.Bitmap.Height);
    Vorschau.btnA3Click(nil);
    CheckEquals('A 3', Vorschau.btnA3.Caption);
    CheckEquals(794, bild.Picture.Bitmap.Width);
    CheckEquals(1123, bild.Picture.Bitmap.Height);

    Vorschau.btnWert3Click(nil);
    CheckEquals(2, Vorschau.QRPreview1.PageNumber);
    Check(Pos('Seite 2 von ',
      Vorschau.lblWert2.Caption) > 0);
    Vorschau.btnWert4Click(nil);
    CheckEquals(Vorschau.FamilienblattSeitenzahl,
      Vorschau.QRPreview1.PageNumber);
    Vorschau.btnWert2Click(nil);
    CheckEquals(Vorschau.FamilienblattSeitenzahl - 1,
      Vorschau.QRPreview1.PageNumber);
  finally
    zeilen.Free;
    Vorschau.Free;
    Bericht.Free;
    Form15 := alterBericht;
    Form16 := alteVorschau;
    gSeitenZahl := alteSeitenzahl;
  end;
end;

procedure TFamilienblattDruckTests.FamilienblattPDFEnthaeltVektorseiten;
var
  Bericht: TForm15;
  Vorschau, alteVorschau: TForm16;
  alterBericht: TForm15;
  alteSeitenzahl, seitenanzahl: Integer;
  zeilen: TStringList;
  pdfText, dateiname: string;
  pdfInhalt: TStringList;
  i: Integer;
begin
  Bericht := nil;
  Vorschau := nil;
  dateiname := NeuePdfDatei;
  alterBericht := Form15;
  alteVorschau := Form16;
  alteSeitenzahl := gSeitenZahl;
  zeilen := TStringList.Create;
  pdfInhalt := TStringList.Create;
  try
    for i := 1 to 150 do
      zeilen.Add('Synthetic family-sheet PDF row ' + IntToStr(i));
    Bericht := TForm15.Create(nil);
    Vorschau := TForm16.Create(nil);
    Form15 := Bericht;
    Form16 := Vorschau;
    Bericht.qrlWert1.Caption := 'Synthetic family sheet PDF';
    Bericht.qrmWert1.Lines.Assign(zeilen);
    Vorschau.BereiteFamilienblattVorschauVor;
    seitenanzahl := Vorschau.FamilienblattSeitenzahl;
    Check(seitenanzahl > 1);

    Vorschau.ExportiereFamilienblattPDF(dateiname);

    Check(FileExists(dateiname));
    pdfInhalt.LoadFromFile(dateiname);
    pdfText := pdfInhalt.Text;
    Check(Pos('%PDF-', pdfText) = 1);
    CheckEquals(seitenanzahl, AnzahlTreffer(pdfText, '/MediaBox'));
    Check(Pos('Tj', pdfText) > 0);
    Check(Pos('/Subtype /Image', pdfText) = 0);
  finally
    zeilen.Free;
    pdfInhalt.Free;
    Vorschau.Free;
    Bericht.Free;
    Form15 := alterBericht;
    Form16 := alteVorschau;
    gSeitenZahl := alteSeitenzahl;
    if FileExists(dateiname) and not DeleteFile(dateiname) then
      raise Exception.Create('Die synthetische PDF-Testdatei konnte nicht entfernt werden.');
  end;
end;

procedure TFamilienblattDruckTests.FamilienblattBewahrtMemoZeilenumbrueche;
var
  einzeln, zusammen: TStringList;
  schrift: TFont;
  erwartet, tatsaechlich: TFamilienblattVorschauSeiten;
  i, y: Integer;
  trenner: array[0..2] of string;
begin
  einzeln := TStringList.Create;
  zusammen := TStringList.Create;
  schrift := TFont.Create;
  erwartet := nil;
  tatsaechlich := nil;
  try
    schrift.Name := 'Arial';
    schrift.Size := 9;
    einzeln.Add('Erste Zeile');
    einzeln.Add('');
    einzeln.Add('  Dritte Zeile');
    erwartet := TFamilienblattVorschauSeiten.Create('Test', '', einzeln,
      schrift, 794, 1123, nil);
    trenner[0] := #13#10;
    trenner[1] := #10;
    trenner[2] := #13;
    for i := 0 to 2 do
    begin
      zusammen.Clear;
      zusammen.Add('Erste Zeile' + trenner[i] + trenner[i] +
        '  Dritte Zeile');
      tatsaechlich := TFamilienblattVorschauSeiten.Create('Test', '',
        zusammen, schrift, 794, 1123, nil);
      CheckEquals(erwartet.Anzahl, tatsaechlich.Anzahl);
      for y := 0 to 1122 do
        Check(CompareMem(erwartet.Seite(0).ScanLine[y],
          tatsaechlich.Seite(0).ScanLine[y], 794 * 3),
          'eingebettete Zeilenumbrueche muessen einzelne Zeilen ergeben');
      FreeAndNil(tatsaechlich);
    end;
  finally
    tatsaechlich.Free;
    erwartet.Free;
    schrift.Free;
    zusammen.Free;
    einzeln.Free;
  end;
end;

procedure TFamilienblattDruckTests.FamilienblattZeigtUndExportiertBild;
var
  Bericht, alterBericht: TForm15;
  Vorschau, alteVorschau: TForm16;
  bild: TImage;
  bitmap: TBitmap;
  bildQuelle: TPicture;
  jpegBild: TJPEGImage;
  pdf: TStringList;
  dateiname, bildPfad, bildDatei, bmpDatei: string;
  alteSeitenzahl: Integer;
  farbe: TColor;
begin
  Bericht := nil;
  Vorschau := nil;
  alterBericht := Form15;
  alteVorschau := Form16;
  alteSeitenzahl := gSeitenZahl;
  dateiname := NeuePdfDatei;
  bildPfad := ChangeFileExt(NeuePdfDatei, '');
  bildDatei := IncludeTrailingPathDelimiter(bildPfad) + 'bilder\b42a.jpg';
  bmpDatei := ChangeFileExt(bildDatei, '.bmp');
  pdf := TStringList.Create;
  bitmap := TBitmap.Create;
  bildQuelle := TPicture.Create;
  jpegBild := TJPEGImage.Create;
  try
    Check(ForceDirectories(ExtractFilePath(bildDatei)));
    bitmap.Width := 20;
    bitmap.Height := 20;
    bitmap.Canvas.Brush.Color := clRed;
    bitmap.Canvas.FillRect(Rect(0, 0, 20, 20));
    jpegBild.Assign(bitmap);
    jpegBild.SaveToFile(bildDatei);
    Bericht := TForm15.Create(nil);
    Vorschau := TForm16.Create(nil);
    Form15 := Bericht;
    Form16 := Vorschau;
    Bericht.qrmWert1.Lines.Add('Eine synthetische Person');
    bildQuelle.LoadFromFile(bildDatei);
    Bericht.SetzeFamilienblattHauptbild(bildQuelle.Graphic);
    bildQuelle.Assign(nil);
    Vorschau.BereiteFamilienblattVorschauVor;
    bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    Check(bild <> nil);
    farbe := ColorToRGB(bild.Picture.Bitmap.Canvas.Pixels[450, 100]);
    Check((GetRValue(farbe) > 240) and (GetGValue(farbe) < 20) and
      (GetBValue(farbe) < 20), 'das geladene JPEG muss in der Vorschau erscheinen');

    Vorschau.ExportiereFamilienblattPDF(dateiname);
    pdf.LoadFromFile(dateiname);
    Check(Pos('/Subtype /Image', pdf.Text) > 0,
      'das ausgewaehlte Bild muss auch im PDF enthalten sein');

    Vorschau.btnA3Click(nil);
    CheckEquals(1123, bild.Picture.Bitmap.Width);
    farbe := ColorToRGB(bild.Picture.Bitmap.Canvas.Pixels[636, 141]);
    Check((GetRValue(farbe) > 240) and (GetGValue(farbe) < 20) and
      (GetBValue(farbe) < 20), 'das Bild muss auf A3 mitskalieren');
    Vorschau.btnA3Click(nil);

    Check(DeleteFile(bildDatei));
    bitmap.SaveToFile(bmpDatei);
    bildQuelle.LoadFromFile(bmpDatei);
    Bericht.SetzeFamilienblattHauptbild(bildQuelle.Graphic);
    bildQuelle.Assign(nil);
    Vorschau.BereiteFamilienblattVorschauVor;
    CheckEquals(ColorToRGB(clRed),
      ColorToRGB(bild.Picture.Bitmap.Canvas.Pixels[450, 100]),
      'auch ein angezeigtes BMP muss im Bericht erscheinen');

    Bericht.SetzeFamilienblattHauptbild(nil);
    Bericht.QRImage2.Picture.Bitmap.Assign(bitmap);
    Vorschau.BereiteFamilienblattVorschauVor;
    CheckEquals(1, Vorschau.FamilienblattSeitenzahl);
    CheckEquals(ColorToRGB(clWhite),
      ColorToRGB(bild.Picture.Bitmap.Canvas.Pixels[450, 100]),
      'ohne Hauptbild darf kein anderes Bild als Hauptperson erscheinen');
  finally
    jpegBild.Free;
    bildQuelle.Free;
    bitmap.Free;
    pdf.Free;
    Vorschau.Free;
    Bericht.Free;
    Form15 := alterBericht;
    Form16 := alteVorschau;
    gSeitenZahl := alteSeitenzahl;
    if FileExists(dateiname) and not DeleteFile(dateiname) then
      raise Exception.Create('Die synthetische PDF-Testdatei konnte nicht entfernt werden.');
    if FileExists(bildDatei) and not DeleteFile(bildDatei) then
      raise Exception.Create('Das synthetische Bild konnte nicht entfernt werden.');
    if FileExists(bmpDatei) and not DeleteFile(bmpDatei) then
      raise Exception.Create('Das synthetische BMP konnte nicht entfernt werden.');
    if DirectoryExists(ExtractFilePath(bildDatei)) and
       not RemoveDir(ExtractFilePath(bildDatei)) then
      raise Exception.Create('Das synthetische Bilderverzeichnis konnte nicht entfernt werden.');
    if DirectoryExists(bildPfad) and not RemoveDir(bildPfad) then
      raise Exception.Create('Das synthetische Testverzeichnis konnte nicht entfernt werden.');
  end;
end;

initialization
  RegisterTest(TFamilienblattDruckTests.Suite);
end.
