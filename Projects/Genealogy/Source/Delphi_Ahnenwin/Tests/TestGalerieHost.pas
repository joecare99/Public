unit TestGalerieHost;

{ W3 Abschluss-Gate: echte TForm1-Hostableitung der Bildergalerie.

  Die Faelle laufen im AHNGoldenTests.dpr-Rumpf, in dem TForm1 und
  DataModule2 aus ihren echten DFMs auf einer frischen Temp-Kopie der
  M12-Fixture erzeugt wurden. Sie benutzen ausschliesslich selbst erzeugte
  JPEGs unter %TEMP%\AHNGolden_<PID>\daten\Bilder\, injizieren den W1-
  Dialogdienst-Mock und pruefen den echten Hostpfad:

    Form1.TabSheet9Show -> Form1.Image2Click -> GalerieTauschBestaetigen
    -> TBilderGalerieFrame -> GalerieTauschAbgeschlossen -> Form1.Image1

  Ja tauscht beide Dateien und meldet die zweite Datei an Image1; Nein und
  Abbrechen aendern weder Dateien noch Image1. Keine Produktivdaten, keine
  Original-EXE, keine Tastensimulation, kein visueller Handtest. }

interface

uses
  TestFramework, ExtCtrls, Graphics, AHNDialogDienst;

type
  TBilderGalerieHostTests = class(TTestCase)
  private
    FNummer: Integer;
    FBilder: string;
    function BildDatei(const ABuchstabe: string): string;
    function AktuelleNummer: Integer;
    function BildSignatur(ABild: TImage): string;
    function BildIstRotDominant(ABild: TImage): Boolean;
    function DateiIstRotDominant(const ADatei: string): Boolean;
    function DateiIstBlauDominant(const ADatei: string): Boolean;
    function DateiBytes(const ADatei: string): AnsiString;
    procedure ErzeugeJpeg(const ABuchstabe: string; AFarbe: TColor);
    procedure LoescheTestBilder;
    procedure HostKlick(AAntwort: TDialogAntwort; out AProtokoll: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestHostVerdrahtetBeideGaleriesCallbacks;
    procedure TestJaTauschtDateienUndSetztImage1;
    procedure TestNeinLaesstDateienUndImage1Unveraendert;
    procedure TestAbbrechenLaesstDateienUndImage1Unveraendert;
  end;

implementation

uses
  SysUtils, Classes, Forms, Controls, JPEG,
  AHNDatenmodul, AHNHauptfenster, AHNBilderGalerie, AHNBilderGalerieSignale,
  AHNBilderGalerieVM, GoldenKontext;

function RotAnteil(AColor: TColor): Byte;
begin
  Result := Byte(ColorToRGB(AColor));
end;

function GruenAnteil(AColor: TColor): Byte;
begin
  Result := Byte(ColorToRGB(AColor) shr 8);
end;

function BlauAnteil(AColor: TColor): Byte;
begin
  Result := Byte(ColorToRGB(AColor) shr 16);
end;

function TBilderGalerieHostTests.BildDatei(const ABuchstabe: string): string;
begin
  Result := FBilder + 'b' + IntToStr(FNummer) + ABuchstabe + '.jpg';
end;

function TBilderGalerieHostTests.AktuelleNummer: Integer;
begin
  Result := DataModule2.tblPersonenNummer.AsInteger;
  if Result <= 0 then
    Result := 1;
end;

function TBilderGalerieHostTests.BildSignatur(ABild: TImage): string;
var
  bitmap: TBitmap;
begin
  if ABild = nil then
  begin
    Result := '<kein Bild>';
    Exit;
  end;
  if not Assigned(ABild.Picture.Graphic) then
  begin
    Result := '<leer>';
    Exit;
  end;
  bitmap := TBitmap.Create;
  try
    bitmap.Assign(ABild.Picture.Graphic);
    Result := ABild.Picture.Graphic.ClassName + '|' +
      IntToStr(bitmap.Width) + 'x' + IntToStr(bitmap.Height) + '|' +
      IntToHex(ColorToRGB(bitmap.Canvas.Pixels[0, 0]), 8);
  finally
    bitmap.Free;
  end;
end;

function TBilderGalerieHostTests.BildIstRotDominant(ABild: TImage): Boolean;
var
  bitmap: TBitmap;
  farbe: TColor;
begin
  Result := False;
  if (ABild = nil) or (not Assigned(ABild.Picture.Graphic)) then
    Exit;
  bitmap := TBitmap.Create;
  try
    bitmap.Assign(ABild.Picture.Graphic);
    farbe := bitmap.Canvas.Pixels[0, 0];
    Result := (RotAnteil(farbe) > GruenAnteil(farbe)) and
      (RotAnteil(farbe) > BlauAnteil(farbe));
  finally
    bitmap.Free;
  end;
end;

function TBilderGalerieHostTests.DateiIstRotDominant(const ADatei: string): Boolean;
var
  jpeg: TJPEGImage;
  bitmap: TBitmap;
  farbe: TColor;
begin
  Result := False;
  if not FileExists(ADatei) then
    Exit;
  jpeg := TJPEGImage.Create;
  bitmap := TBitmap.Create;
  try
    jpeg.LoadFromFile(ADatei);
    bitmap.Assign(jpeg);
    farbe := bitmap.Canvas.Pixels[0, 0];
    Result := (RotAnteil(farbe) > GruenAnteil(farbe)) and
      (RotAnteil(farbe) > BlauAnteil(farbe));
  finally
    bitmap.Free;
    jpeg.Free;
  end;
end;

function TBilderGalerieHostTests.DateiIstBlauDominant(const ADatei: string): Boolean;
var
  jpeg: TJPEGImage;
  bitmap: TBitmap;
  farbe: TColor;
begin
  Result := False;
  if not FileExists(ADatei) then
    Exit;
  jpeg := TJPEGImage.Create;
  bitmap := TBitmap.Create;
  try
    jpeg.LoadFromFile(ADatei);
    bitmap.Assign(jpeg);
    farbe := bitmap.Canvas.Pixels[0, 0];
    Result := (BlauAnteil(farbe) > GruenAnteil(farbe)) and
      (BlauAnteil(farbe) > RotAnteil(farbe));
  finally
    bitmap.Free;
    jpeg.Free;
  end;
end;

function TBilderGalerieHostTests.DateiBytes(const ADatei: string): AnsiString;
var
  stream: TFileStream;
begin
  Result := '';
  if not FileExists(ADatei) then
    Exit;
  stream := TFileStream.Create(ADatei, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, stream.Size);
    if stream.Size > 0 then
      stream.ReadBuffer(Result[1], stream.Size);
  finally
    stream.Free;
  end;
end;

procedure TBilderGalerieHostTests.ErzeugeJpeg(const ABuchstabe: string;
  AFarbe: TColor);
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
    jpeg.SaveToFile(BildDatei(ABuchstabe));
  finally
    jpeg.Free;
    bitmap.Free;
  end;
end;

procedure TBilderGalerieHostTests.LoescheTestBilder;
begin
  if FileExists(BildDatei('a')) then
    SysUtils.DeleteFile(PChar(BildDatei('a')));
  if FileExists(BildDatei('b')) then
    SysUtils.DeleteFile(PChar(BildDatei('b')));
end;

procedure TBilderGalerieHostTests.SetUp;
begin
  inherited SetUp;
  if SetupFehler <> '' then
    raise Exception.Create('Golden-Setup ungueltig: ' + SetupFehler);
  Check(Assigned(Form1), 'TForm1 muss aus der echten DFM stammen');
  Check(Assigned(Form1.BilderGalerie), 'Galerie-Frame muss vorhanden sein');
  if (not Assigned(Form1)) or (not Assigned(Form1.BilderGalerie)) then
    Exit;
  FBilder := IncludeTrailingPathDelimiter(TempDatenPfad) + 'Bilder\';
  if not ForceDirectories(FBilder) then
    raise Exception.Create('TEMP-Bilderordner nicht anlegbar: ' + FBilder);
  FNummer := AktuelleNummer;
  LoescheTestBilder;
  { Echte Host-Verdrahtung; TabSheet9Show ist guardiert und idempotent. }
  Form1.tabBilderShow(nil);
end;

procedure TBilderGalerieHostTests.TearDown;
begin
  LoescheTestBilder;
  inherited TearDown;
end;

procedure TBilderGalerieHostTests.HostKlick(AAntwort: TDialogAntwort;
  out AProtokoll: string);
var
  mockObj: TStriktDialogDienstMock;
  mockIntf: IAHNDialogDienst;
  vorher: IAHNDialogDienst;
begin
  AProtokoll := '';
  vorher := DialogDienst;
  mockObj := TStriktDialogDienstMock.Create([AAntwort], []);
  mockIntf := mockObj;
  SetDialogDienst(mockIntf);
  try
    Form1.MeldeGalerieKontext(TempDatenPfad, FNummer, 'CARE', 'Joe');
    Form1.Image2Click(Form1.BilderGalerie.FindComponent('imgGalerie'));
    Form1.Image2Click(Form1.BilderGalerie.FindComponent('imgWert3'));
    AProtokoll := mockObj.ProtokollText;
    CheckEquals(1, mockObj.ProtokollAnzahl,
      'genau eine echte Host-Bestaetigungsfrage');
    CheckEquals('FRAGE=Bild 1 und Bild 2 vertauschen ?|mtConfirmation|' +
      '[mbYes,mbNo]|0|' + AntwortText(AAntwort),
      mockObj.ProtokollZeile(0), 'originale Dialogparameter');
  finally
    SetDialogDienst(vorher);
    mockIntf := nil;
  end;
end;

procedure TBilderGalerieHostTests.TestHostVerdrahtetBeideGaleriesCallbacks;
var
  frageHandler: TBilderGalerieFrageEreignis;
  anzeigeHandler: TBilderGalerieAnzeigeEreignis;
begin
  { Schritt 7: der Host bindet keine 1:1-Callbacks mehr direkt auf den View;
    die VM-Aktionslisten tragen die echten Host-Handler. }
  Check(Assigned(Form1.BilderGalerie.VM), 'Frame besitzt das VM aus FormCreate');
  frageHandler := Form1.GalerieTauschBestaetigen;
  anzeigeHandler := Form1.GalerieTauschAbgeschlossen;
  Check(Form1.BilderGalerie.VM.AktionFrage.Enthaelt(frageHandler),
    'Host abonniert die Rueckfrage des VMs');
  Check(Form1.BilderGalerie.VM.AktionAnzeige.Enthaelt(anzeigeHandler),
    'Host abonniert die Image1-Aktion des VMs');
  Check(TMethod(frageHandler).Data = Form1,
    'Abonnent gehoert dem Host, nicht dem Frame');
  Check(Form1.GalerieKontextEreignisse.Enthaelt(
    Form1.BilderGalerie.VM.KontextEingetroffen),
    'VM abonniert die Host-Kontextliste');
  Check(Form1.GalerieVerlassenEreignisse.Enthaelt(
    Form1.BilderGalerie.VM.VerlassenEingetroffen),
    'VM abonniert die Host-Verlassenliste');
  Check(Form1.BilderGalerie.KlickEreignisse.Enthaelt(
    Form1.BilderGalerie.VM.KlickEingetroffen),
    'VM abonniert die Klickliste des Views');
end;

procedure TBilderGalerieHostTests.TestJaTauschtDateienUndSetztImage1;
var
  protokoll: string;
  vorherA, vorherB: AnsiString;
begin
  ErzeugeJpeg('a', clRed);
  ErzeugeJpeg('b', clBlue);
  vorherA := DateiBytes(BildDatei('a'));
  vorherB := DateiBytes(BildDatei('b'));
  CheckTrue(vorherA <> vorherB, 'zwei unterscheidbare Testbilder');

  HostKlick(daJa, protokoll);

  Check(Pos('|Ja', protokoll) > 0, 'Host hat Ja erhalten');
  CheckTrue(DateiIstBlauDominant(BildDatei('a')),
    'zweites Bild steht danach in der ersten Datei');
  CheckTrue(DateiIstRotDominant(BildDatei('b')),
    'erstes Bild steht danach in der zweiten Datei');
  CheckTrue(BildIstRotDominant(Form1.BearbeitenFrame.imgPersonenbild),
    'Host laedt die zweite Datei in Image1; nach dem Tausch ist sie rot');
  CheckEquals('', Form1.BilderGalerie.lblWert98.Caption,
    'Host lasst die Frame-Auswahl nach dem Tausch zuruecksetzen');
  CheckEquals('', Form1.BilderGalerie.lblWert94.Caption,
    'Host lasst die Frame-Auswahl nach dem Tausch zuruecksetzen');
end;

procedure TBilderGalerieHostTests.TestNeinLaesstDateienUndImage1Unveraendert;
var
  protokoll, signatur: string;
  vorherA, vorherB: AnsiString;
begin
  ErzeugeJpeg('a', clRed);
  ErzeugeJpeg('b', clBlue);
  vorherA := DateiBytes(BildDatei('a'));
  vorherB := DateiBytes(BildDatei('b'));
  signatur := BildSignatur(Form1.BearbeitenFrame.imgPersonenbild);

  HostKlick(daNein, protokoll);

  Check(Pos('|Nein', protokoll) > 0, 'Host hat Nein erhalten');
  Check(vorherA = DateiBytes(BildDatei('a')),
    'erste Datei bleibt bytegleich');
  Check(vorherB = DateiBytes(BildDatei('b')),
    'zweite Datei bleibt bytegleich');
  CheckEquals(signatur, BildSignatur(Form1.BearbeitenFrame.imgPersonenbild),
    'Image1 bleibt unveraendert');
  CheckEquals('', Form1.BilderGalerie.lblWert98.Caption,
    'Auswahl wird zurueckgesetzt');
end;

procedure TBilderGalerieHostTests.TestAbbrechenLaesstDateienUndImage1Unveraendert;
var
  protokoll, signatur: string;
  vorherA, vorherB: AnsiString;
begin
  ErzeugeJpeg('a', clRed);
  ErzeugeJpeg('b', clBlue);
  vorherA := DateiBytes(BildDatei('a'));
  vorherB := DateiBytes(BildDatei('b'));
  signatur := BildSignatur(Form1.BearbeitenFrame.imgPersonenbild);

  HostKlick(daAbbrechen, protokoll);

  Check(Pos('|Abbrechen', protokoll) > 0, 'Host hat Abbrechen erhalten');
  Check(vorherA = DateiBytes(BildDatei('a')),
    'erste Datei bleibt bytegleich');
  Check(vorherB = DateiBytes(BildDatei('b')),
    'zweite Datei bleibt bytegleich');
  CheckEquals(signatur, BildSignatur(Form1.BearbeitenFrame.imgPersonenbild),
    'Image1 bleibt unveraendert');
  CheckEquals('', Form1.BilderGalerie.lblWert94.Caption,
    'Auswahl wird zurueckgesetzt');
end;

initialization
  RegisterTest(TBilderGalerieHostTests.Suite);
end.
