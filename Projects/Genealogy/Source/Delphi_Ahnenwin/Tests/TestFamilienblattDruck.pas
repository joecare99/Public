unit TestFamilienblattDruck;

interface

implementation

uses
  Windows, SysUtils, Classes, Graphics, JPEG, Forms, Controls, ExtCtrls, StrUtils,
  Printers,
  TestFramework, AHNFamilienblattDruckDienst, AHNDruckvorschau,
  AHNGlobals, AHNFamilienblattVorschauSeiten;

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
    procedure FamilienblattNutztDieSeitenbreite;
    procedure FamilienblattVerwendetDieGewaehlteSchrift;
    procedure FamilienblattBrichtLangeWoerterVorDemBildUm;
    procedure OrtsUndNamenslistenNutzenMehrspaltigeVorschau;
  end;

  function AnzahlTintenZeilen(ABitmap: TBitmap; ALinks, AOben, ARechts,
    AUnten: Integer): Integer; forward;

  procedure TFamilienblattDruckTests.OrtsUndNamenslistenNutzenMehrspaltigeVorschau;
  var
    vorschau, alteVorschau: TDruckvorschauForm;
    zeilen, pdf: TStringList;
    bild: TImage;
    dateiname: string;
    alteSeitenzahl, spalten, i: Integer;
  begin
    vorschau := nil;
    alteVorschau := DruckvorschauForm;
    alteSeitenzahl := gSeitenZahl;
    dateiname := NeuePdfDatei;
    zeilen := TStringList.Create;
    pdf := TStringList.Create;
    try
      vorschau := TDruckvorschauForm.Create(nil);
      DruckvorschauForm := vorschau;
      bild := vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
      for spalten := 2 to 3 do
      begin
        zeilen.Clear;
        for i := 1 to 200 do
          zeilen.Add('Eintrag ' + IntToStr(i));
        vorschau.SetzeVorschaustandard;
        vorschau.SetzeVorschauSpalten(spalten);
        vorschau.BereiteListenVorschauVor('Testliste', zeilen, '', 0, False,
          'Synthetischer Kopf');
        zeilen.Clear;
        CheckEquals('Synthetischer Kopf', vorschau.ListenKopf);
        CheckEquals('Arial', vorschau.VorschauSchrift.Name);
        CheckEquals(9, vorschau.VorschauSchrift.Size);
        Check(vorschau.FamilienblattSeitenzahl > 1);
        Check(AnzahlTintenZeilen(bild.Picture.Bitmap,
          400, 82, 730, 105) > 0, 'die zweite Spalte muss sichtbar sein');
        vorschau.ExportiereFamilienblattPDF(dateiname);
        pdf.LoadFromFile(dateiname);
        CheckEquals(vorschau.FamilienblattSeitenzahl,
          AnzahlTreffer(pdf.Text, '/MediaBox'));
        Check(Pos('/Subtype /Image', pdf.Text) = 0);
        Check(DeleteFile(dateiname));
        vorschau.btnA3Click(nil);
        CheckEquals(1123, bild.Picture.Bitmap.Width);
        Check(vorschau.FamilienblattSeitenzahl > 0);
        vorschau.btnA3Click(nil);
      end;
    finally
      if FileExists(dateiname) then DeleteFile(dateiname);
      pdf.Free;
      zeilen.Free;
      vorschau.Free;
      DruckvorschauForm := alteVorschau;
      gSeitenZahl := alteSeitenzahl;
    end;
  end;

function AnzahlTintenZeilen(ABitmap: TBitmap; ALinks, AOben, ARechts,
  AUnten: Integer): Integer;
var
  x, y: Integer;
begin
  Result := 0;
  for y := AOben to AUnten do
    for x := ALinks to ARechts do
      if ColorToRGB(ABitmap.Canvas.Pixels[x, y]) <> ColorToRGB(clWhite) then
      begin
        Inc(Result);
        Break;
      end;
end;

procedure TFamilienblattDruckTests.FamilienblattBrichtLangeWoerterVorDemBildUm;
var
  zeilen: TStringList;
  schrift: TFont;
  seiten: TFamilienblattVorschauSeiten;
  bild, ziel: TBitmap;
begin
  zeilen := TStringList.Create;
  schrift := TFont.Create;
  bild := TBitmap.Create;
  ziel := TBitmap.Create;
  seiten := nil;
  try
    schrift.Name := 'Arial';
    schrift.Size := 9;
    bild.Width := 20;
    bild.Height := 20;
    bild.Canvas.Brush.Color := clWhite;
    bild.Canvas.FillRect(Rect(0, 0, 20, 20));
    bild.Transparent := True;
    bild.TransparentColor := clWhite;
    zeilen.Add(StringOfChar('W', 200));
    seiten := TFamilienblattVorschauSeiten.Create('Test', '', zeilen,
      schrift, 794, 1123, bild);
    ziel.Width := 794 * 2;
    ziel.Height := 1123 * 2;
    seiten.ZeichneSeite(ziel.Canvas, ziel.Width, ziel.Height, 0);
    Check(AnzahlTintenZeilen(ziel, 51 * 2, 82 * 2, 500 * 2,
      220 * 2) > 0, 'der lange Text muss sichtbar sein');
    CheckEquals(0, AnzahlTintenZeilen(ziel, 602 * 2, 82 * 2,
      742 * 2, 220 * 2),
      'auch gross skaliert darf Text nicht in das Bild hineinragen');
  finally
    seiten.Free;
    ziel.Free;
    bild.Free;
    schrift.Free;
    zeilen.Free;
  end;
end;

procedure TFamilienblattDruckTests.FamilienblattNutztDieSeitenbreite;
var
  zeilen: TStringList;
  seiten: TFamilienblattVorschauSeiten;
  ziel: TBitmap;
  breite, hoehe, i, x, y, links, rechts: Integer;
  faktor: Double;
begin
  zeilen := TStringList.Create;
  seiten := nil;
  ziel := TBitmap.Create;
  try
    zeilen.Add('Synthetische Familienblattzeile');
    for i := 0 to 4 do
    begin
      case i of
        0: begin breite := 794; hoehe := 1123; end;
        1: begin breite := 1123; hoehe := 1587; end;
        2: begin breite := 1123; hoehe := 794; end;
        3: begin breite := 1587; hoehe := 1123; end;
      else
        begin breite := 794; hoehe := 1123; end;
      end;
      seiten := TFamilienblattVorschauSeiten.Create('Test', '', zeilen,
        nil, breite, hoehe, nil);
      if i = 4 then
      begin
        ziel.Width := breite * 2;
        ziel.Height := hoehe * 2;
      end
      else
      begin
        ziel.Width := breite;
        ziel.Height := hoehe;
      end;
      seiten.ZeichneSeite(ziel.Canvas, ziel.Width, ziel.Height, 0);
      if breite < hoehe then
        faktor := ziel.Width / 794
      else
        faktor := ziel.Height / 794;
      y := Round(57 * faktor);
      links := -1;
      rechts := -1;
      for x := 0 to ziel.Width - 1 do
        if ColorToRGB(ziel.Canvas.Pixels[x, y]) = ColorToRGB(clBlack) then
        begin
          if links < 0 then links := x;
          rechts := x;
        end;
      Check((links >= ziel.Width * 4 div 100) and
        (links <= ziel.Width * 9 div 100),
        'linker Seitenrand im Format ' + IntToStr(i));
      Check((rechts >= ziel.Width * 90 div 100) and
        (rechts <= ziel.Width * 96 div 100),
        'die Kopfzeile muss die nutzbare Breite erreichen, Format ' +
        IntToStr(i));
      FreeAndNil(seiten);
    end;
  finally
    ziel.Free;
    seiten.Free;
    zeilen.Free;
  end;
end;

procedure TFamilienblattDruckTests.FamilienblattVerwendetDieGewaehlteSchrift;
var
  zeilen: TStringList;
  schrift: TFont;
  seiten: TFamilienblattVorschauSeiten;
  ziel, referenz: TBitmap;
  faktor, erwartet, tatsaechlich: Integer;
begin
  zeilen := TStringList.Create;
  schrift := TFont.Create;
  seiten := nil;
  ziel := TBitmap.Create;
  referenz := TBitmap.Create;
  try
    schrift.Name := 'Arial';
    schrift.Size := 12;
    zeilen.Add('MMMMMMMMMMMM');
    seiten := TFamilienblattVorschauSeiten.Create('Test', '', zeilen,
      schrift, 794, 1123, nil);
    for faktor := 1 to 2 do
    begin
      ziel.Width := 794 * faktor;
      ziel.Height := 1123 * faktor;
      seiten.ZeichneSeite(ziel.Canvas, ziel.Width, ziel.Height, 0);
      referenz.Width := 450 * faktor;
      referenz.Height := 50 * faktor;
      referenz.Canvas.Brush.Color := clWhite;
      referenz.Canvas.FillRect(Rect(0, 0, referenz.Width, referenz.Height));
      referenz.Canvas.Font.Assign(schrift);
      referenz.Canvas.Font.Height := schrift.Height * faktor;
      referenz.Canvas.Font.Color := clBlack;
      referenz.Canvas.TextOut(0, 0, zeilen[0]);
      erwartet := AnzahlTintenZeilen(referenz, 0, 0,
        referenz.Width - 1, referenz.Height - 1);
      tatsaechlich := AnzahlTintenZeilen(ziel, 51 * faktor, 80 * faktor,
        450 * faktor, 110 * faktor);
      Check(erwartet > 0);
      CheckEquals(erwartet, tatsaechlich,
        'die gewaehlte Schriftgroesse muss auch beim Drucken gelten');
    end;
  finally
    referenz.Free;
    ziel.Free;
    seiten.Free;
    schrift.Free;
    zeilen.Free;
  end;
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
  Vorschau, alteVorschau: TDruckvorschauForm;
  alteSeitenzahl, seitenanzahl, i: Integer;
  zeilen: TStringList;
  bild: TImage;
  schrift: TFont;
begin
  Vorschau := nil;
  alteVorschau := DruckvorschauForm;
  alteSeitenzahl := gSeitenZahl;
  zeilen := TStringList.Create;
  schrift := TFont.Create;
  try
    for i := 1 to 150 do
      zeilen.Add('Synthetic family-sheet row ' + IntToStr(i) +
        ' with enough text to exercise wrapping and pagination.');
    Vorschau := TDruckvorschauForm.Create(nil);
    DruckvorschauForm := Vorschau;
    schrift.Name := 'Arial';
    schrift.Size := 9;
    Vorschau.BereiteFamilienblattVorschauVor('Synthetic family sheet',
      'Renderer integration test', zeilen, schrift, nil);

    Check(Vorschau.FamilienblattVorschauAktiv);
    Check(Vorschau.FamilienblattSeitenzahl > 1);
    CheckEquals(1, Vorschau.VorschauSeite);
    Check(Pos('Seite 1 von ' +
      IntToStr(Vorschau.FamilienblattSeitenzahl),
      Vorschau.lblWert2.Caption) > 0);
    bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    Check(bild <> nil);
    Check(bild.Parent <> nil);
    Check(bild.Parent.Parent = Vorschau.panVorschau);
    Check(bild.Parent.Visible);
    Check(bild.Picture.Graphic is TBitmap);
    CheckEquals(794, bild.Picture.Bitmap.Width);
    CheckEquals(1123, bild.Picture.Bitmap.Height);
    Vorschau.SetzeVorschauAusrichtung(True);
    seitenanzahl := Vorschau.FamilienblattSeitenzahl;
    zeilen.Clear;
    Vorschau.SetzeVorschauAusrichtung(True);
    CheckEquals(seitenanzahl, Vorschau.FamilienblattSeitenzahl);
    CheckEquals(1123, bild.Picture.Bitmap.Width);
    CheckEquals(794, bild.Picture.Bitmap.Height);
    Vorschau.SetzeVorschauAusrichtung(False);
    CheckEquals(794, bild.Picture.Bitmap.Width);
    CheckEquals(1123, bild.Picture.Bitmap.Height);
    schrift.Name := 'Arial';
    schrift.Size := 12;
    Vorschau.SetzeVorschauSchrift(schrift);
    CheckEquals(12, Vorschau.VorschauSchrift.Size);
    Vorschau.showprev(1);
    Vorschau.showpagenumber;
    CheckEquals(1, Vorschau.VorschauSeite);
    CheckEquals(794, bild.Width);

    Vorschau.SpinEdit1.Value := 70;
    Vorschau.SpinEdit1Change(nil);
    CheckEquals(70, Vorschau.VorschauZoom);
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
    CheckEquals(2, Vorschau.VorschauSeite);
    Check(Pos('Seite 2 von ',
      Vorschau.lblWert2.Caption) > 0);
    Vorschau.btnWert4Click(nil);
    CheckEquals(Vorschau.FamilienblattSeitenzahl,
      Vorschau.VorschauSeite);
    Vorschau.btnWert2Click(nil);
    CheckEquals(Vorschau.FamilienblattSeitenzahl - 1,
      Vorschau.VorschauSeite);
    Vorschau.btnWert1Click(nil);
    Vorschau.btnWert2Click(nil);
    CheckEquals(1, Vorschau.VorschauSeite);
  finally
    schrift.Free;
    zeilen.Free;
    Vorschau.Free;
    DruckvorschauForm := alteVorschau;
    gSeitenZahl := alteSeitenzahl;
  end;
end;

procedure TFamilienblattDruckTests.FamilienblattPDFEnthaeltVektorseiten;
var
  Vorschau, alteVorschau: TDruckvorschauForm;
  alteSeitenzahl, seitenanzahl: Integer;
  zeilen: TStringList;
  schrift: TFont;
  pdfText, dateiname: string;
  pdfInhalt: TStringList;
  i: Integer;
begin
  Vorschau := nil;
  dateiname := NeuePdfDatei;
  alteVorschau := DruckvorschauForm;
  alteSeitenzahl := gSeitenZahl;
  zeilen := TStringList.Create;
  schrift := TFont.Create;
  pdfInhalt := TStringList.Create;
  try
    for i := 1 to 150 do
      zeilen.Add('Synthetic family-sheet PDF row ' + IntToStr(i));
    Vorschau := TDruckvorschauForm.Create(nil);
    DruckvorschauForm := Vorschau;
    schrift.Name := 'Arial';
    schrift.Size := 9;
    Vorschau.BereiteFamilienblattVorschauVor('Synthetic family sheet PDF',
      '', zeilen, schrift, nil);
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
    schrift.Free;
    pdfInhalt.Free;
    Vorschau.Free;
    DruckvorschauForm := alteVorschau;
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
  Vorschau, alteVorschau: TDruckvorschauForm;
  bild: TImage;
  bitmap: TBitmap;
  bildQuelle: TPicture;
  jpegBild: TJPEGImage;
  schrift: TFont;
  zeilen: TStringList;
  pdf: TStringList;
  dateiname, bildPfad, bildDatei, bmpDatei: string;
  alteSeitenzahl: Integer;
  farbe: TColor;
begin
  Vorschau := nil;
  alteVorschau := DruckvorschauForm;
  alteSeitenzahl := gSeitenZahl;
  dateiname := NeuePdfDatei;
  bildPfad := ChangeFileExt(NeuePdfDatei, '');
  bildDatei := IncludeTrailingPathDelimiter(bildPfad) + 'bilder\b42a.jpg';
  bmpDatei := ChangeFileExt(bildDatei, '.bmp');
  pdf := TStringList.Create;
  bitmap := TBitmap.Create;
  bildQuelle := TPicture.Create;
  jpegBild := TJPEGImage.Create;
  schrift := TFont.Create;
  zeilen := TStringList.Create;
  try
    Check(ForceDirectories(ExtractFilePath(bildDatei)));
    bitmap.Width := 20;
    bitmap.Height := 20;
    bitmap.Canvas.Brush.Color := clRed;
    bitmap.Canvas.FillRect(Rect(0, 0, 20, 20));
    jpegBild.Assign(bitmap);
    jpegBild.SaveToFile(bildDatei);
    Vorschau := TDruckvorschauForm.Create(nil);
    DruckvorschauForm := Vorschau;
    schrift.Name := 'Arial';
    schrift.Size := 9;
    zeilen.Add('Eine synthetische Person');
    bildQuelle.LoadFromFile(bildDatei);
    Vorschau.BereiteFamilienblattVorschauVor('', '', zeilen, schrift,
      bildQuelle.Graphic);
    bildQuelle.Assign(nil);
    bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    Check(bild <> nil);
    farbe := ColorToRGB(bild.Picture.Bitmap.Canvas.Pixels[700, 115]);
    Check((GetRValue(farbe) > 240) and (GetGValue(farbe) < 20) and
      (GetBValue(farbe) < 20), 'das geladene JPEG muss in der Vorschau erscheinen');

    Vorschau.ExportiereFamilienblattPDF(dateiname);
    pdf.LoadFromFile(dateiname);
    Check(Pos('/Subtype /Image', pdf.Text) > 0,
      'das ausgewaehlte Bild muss auch im PDF enthalten sein');

    Vorschau.btnA3Click(nil);
    CheckEquals(1123, bild.Picture.Bitmap.Width);
    farbe := ColorToRGB(bild.Picture.Bitmap.Canvas.Pixels[990, 163]);
    Check((GetRValue(farbe) > 240) and (GetGValue(farbe) < 20) and
      (GetBValue(farbe) < 20), 'das Bild muss auf A3 mitskalieren');
    Vorschau.btnA3Click(nil);

    Check(DeleteFile(bildDatei));
    bitmap.SaveToFile(bmpDatei);
    bildQuelle.LoadFromFile(bmpDatei);
    Vorschau.BereiteFamilienblattVorschauVor('', '', zeilen, schrift,
      bildQuelle.Graphic);
    bildQuelle.Assign(nil);
    CheckEquals(ColorToRGB(clRed),
      ColorToRGB(bild.Picture.Bitmap.Canvas.Pixels[700, 115]),
      'auch ein angezeigtes BMP muss im Bericht erscheinen');

    Vorschau.BereiteFamilienblattVorschauVor('', '', zeilen, schrift, nil);
    CheckEquals(1, Vorschau.FamilienblattSeitenzahl);
    CheckEquals(ColorToRGB(clWhite),
      ColorToRGB(bild.Picture.Bitmap.Canvas.Pixels[700, 115]),
      'ohne Hauptbild darf kein anderes Bild als Hauptperson erscheinen');
  finally
    jpegBild.Free;
    schrift.Free;
    zeilen.Free;
    bildQuelle.Free;
    bitmap.Free;
    pdf.Free;
    Vorschau.Free;
    DruckvorschauForm := alteVorschau;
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
