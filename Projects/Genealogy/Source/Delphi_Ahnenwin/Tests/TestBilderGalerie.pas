unit TestBilderGalerie;

{ W3 DUnit-Gates for the picture-gallery TFrame.
  Every test owns a fresh temporary directory and a real, generated JPEG;
  no BDE, productive data or external image fixture is used. }

interface

uses
  TestFramework, SysUtils, Classes, Windows, Forms, Controls, Graphics,
  ExtCtrls, JPEG, AHNBilderGalerie, AHNBilderGalerieSignale, AHNBilderGalerieVM;

type
  TBilderGalerieTests = class(TTestCase)
  private
    FTemp: string;
    FBilder: string;
    FFrame: TBilderGalerieFrame;
    FVM: TBilderGalerieViewModel;
    FKontext: TBilderGalerieKontextListe;
    FVerlassen: TBilderGalerieVerlassenListe;
    FFrageAntwort: Boolean;
    FFrageAnzahl: Integer;
    FFrageText: string;
    FAktualisierungAnzahl: Integer;
    FAktualisierungsDatei: string;
    FAktualisierungsSender: TObject;
    function BildSlot(ANummer: Integer): TImage;
    function TauschFragen(Sender: TObject; const AFrage: string): Boolean;
    procedure TauschAbgeschlossen(Sender: TObject; const AAnzeigeDatei: string);
    procedure ErzeugeJpeg(const AName: string; AFarbe: TColor);
    function PixelFarbe(const ADatei: string): TColor;
    function DateiBytes(const ADatei: string): AnsiString;
    function RotDominant(const ADatei: string): Boolean;
    function BlauDominant(const ADatei: string): Boolean;
    procedure LoescheTestOrdner;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestDfmControlsAndLayout;
    procedure TestLiestBilderInHistorischerSlotreihenfolge;
    procedure TestHostVerdrahtetBeideTauschCallbacks;
    procedure TestLeerePersonSetztSichtbarenZustandZurueck;
    procedure TestVerlassenLeertHistorischNurSlots2Bis25;
    procedure TestKlicksProtokollierenErsteUndZweiteAuswahl;
    procedure TestBilderBisYWerdenGeladen;
    procedure TestTauschAblehnungLaesstDateienUnveraendert;
    procedure TestTauschBestaetigungSchreibtBeideDateienUndMeldetRefresh;
    procedure TestDerselbeBildslotWirdAlsZweiterKlickGewertet;
    procedure TestZweiteAuswahlOhneHandlerWirdZurueckgesetzt;
  end;

implementation

function TBilderGalerieTests.BildSlot(ANummer: Integer): TImage;
begin
  { Image2 ist der Auswahl-Slot und heisst jetzt imgGalerie, die uebrigen
    Slots(imgWert3..imgWert26) tragen ihre Nummer im Namen. }
  if ANummer = 2 then
    Result := FFrame.FindComponent('imgGalerie') as TImage
  else
    Result := FFrame.FindComponent('imgWert' + IntToStr(ANummer)) as TImage;
end;

function TBilderGalerieTests.TauschFragen(Sender: TObject;
  const AFrage: string): Boolean;
begin
  Inc(FFrageAnzahl);
  FFrageText := AFrage;
  Result := FFrageAntwort;
end;

procedure TBilderGalerieTests.TauschAbgeschlossen(Sender: TObject;
  const AAnzeigeDatei: string);
begin
  Inc(FAktualisierungAnzahl);
  FAktualisierungsDatei := AAnzeigeDatei;
  FAktualisierungsSender := Sender;
end;

function TBilderGalerieTests.PixelFarbe(const ADatei: string): TColor;
var
  jpeg: TJPEGImage;
  bitmap: TBitmap;
begin
  jpeg := TJPEGImage.Create;
  bitmap := TBitmap.Create;
  try
    jpeg.LoadFromFile(ADatei);
    bitmap.Assign(jpeg);
    Result := bitmap.Canvas.Pixels[0, 0];
  finally
    bitmap.Free;
    jpeg.Free;
  end;
end;

function TBilderGalerieTests.DateiBytes(const ADatei: string): AnsiString;
var
  stream: TFileStream;
begin
  stream := TFileStream.Create(ADatei, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, stream.Size);
    if stream.Size > 0 then
      stream.ReadBuffer(Result[1], stream.Size);
  finally
    stream.Free;
  end;
end;

function TBilderGalerieTests.RotDominant(const ADatei: string): Boolean;
var
  farbe: TColor;
begin
  farbe := PixelFarbe(ADatei);
  Result := (GetRValue(ColorToRGB(farbe)) > GetGValue(ColorToRGB(farbe))) and
    (GetRValue(ColorToRGB(farbe)) > GetBValue(ColorToRGB(farbe)));
end;

function TBilderGalerieTests.BlauDominant(const ADatei: string): Boolean;
var
  farbe: TColor;
begin
  farbe := PixelFarbe(ADatei);
  Result := (GetBValue(ColorToRGB(farbe)) > GetGValue(ColorToRGB(farbe))) and
    (GetBValue(ColorToRGB(farbe)) > GetRValue(ColorToRGB(farbe)));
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
  FFrageAntwort := False;
  FFrageAnzahl := 0;
  FFrageText := '';
  FAktualisierungAnzahl := 0;
  FAktualisierungsDatei := '';
  FAktualisierungsSender := nil;
  FFrame := TBilderGalerieFrame.Create(nil);
  FKontext := TBilderGalerieKontextListe.Create;
  FVerlassen := TBilderGalerieVerlassenListe.Create;
  FVM := TBilderGalerieViewModel.Create(0);
  { Dieselbe Kette wie in FormCreate/VerdrahteGalerieSignale, nur ohne Host. }
  FVM.AbonniereKontext(FKontext);
  FVM.AbonniereVerlassen(FVerlassen);
  FVM.AbonniereKlick(FFrame.KlickEreignisse);
  FFrame.VerbindeViewModel(FVM);
  FVM.AktionFrage.Abonnieren(TauschFragen);
  FVM.AktionAnzeige.Abonnieren(TauschAbgeschlossen);
end;

procedure TBilderGalerieTests.TearDown;
begin
  { Erst abbestellen, bevor das VM mit dem Frame freigegeben wird. }
  FVM.AktionFrage.Abbestellen(TauschFragen);
  FVM.AktionAnzeige.Abbestellen(TauschAbgeschlossen);
  FFrame.Free;
  FFrame := nil;
  FVM := nil;
  FVerlassen.Free;
  FVerlassen := nil;
  FKontext.Free;
  FKontext := nil;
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
  Check(Assigned(FFrame.FindComponent('lblWert72')), 'Personenname vorhanden');
  Check(Assigned(FFrame.FindComponent('lblWert94')), 'Auswahl 2 vorhanden');
  Check(Assigned(FFrame.FindComponent('lblWert95')), 'Auswahlstatus vorhanden');
  Check(Assigned(FFrame.FindComponent('lblWert96')), 'Erster Pfad vorhanden');
  Check(Assigned(FFrame.FindComponent('lblWert97')), 'Zweiter Pfad vorhanden');
  Check(Assigned(FFrame.FindComponent('lblWert98')), 'Erste Auswahl vorhanden');
end;

procedure TBilderGalerieTests.TestHostVerdrahtetBeideTauschCallbacks;
var
  frageHandler: TBilderGalerieFrageEreignis;
begin
  { Schritt 7: der Host bindet keine 1:1-Callbacks mehr auf den View, sondern
    abonniert die Rueckweg-Listen des ViewModels. Der Abonnent gehoert dem
    Test-Host (dieser Testklasse), nicht dem Frame oder dem VM. }
  Check(FFrame.VM = FVM, 'Frame besitzt das verdrahtete ViewModel');
  Check(FVM.AktionFrage.Enthaelt(TauschFragen),
    'Dialogfrage ist auf der Aktionsliste des VMs abonniert');
  Check(FVM.AktionAnzeige.Enthaelt(TauschAbgeschlossen),
    'Image1-Refresh ist auf der Aktionsliste des VMs abonniert');
  frageHandler := TauschFragen;
  Check(TMethod(frageHandler).Data = Self,
    'Abonnent gehoert dem Host, nicht dem View');
  Check(FVM.AktionTexte.Enthaelt(FFrame.ViewTextAusfuehren),
    'View abonniert die Text-Aktion des VMs');
  Check(FVM.AktionBilder.Enthaelt(FFrame.ViewBilderAusfuehren),
    'View abonniert die Bilder-Aktion des VMs');
  Check(FVM.AktionTausch.Enthaelt(FFrame.ViewTauschAusfuehren),
    'View abonniert die Tausch-Aktion des VMs');
  Check(FFrame.KlickEreignisse.Enthaelt(FVM.KlickEingetroffen),
    'VM abonniert die Klick-Liste des Views');
end;

procedure TBilderGalerieTests.TestLiestBilderInHistorischerSlotreihenfolge;
begin
  ErzeugeJpeg('b7a.jpg', clRed);
  ErzeugeJpeg('b7c.jpg', clGreen);
  ErzeugeJpeg('b7s.jpg', clBlue);
  ErzeugeJpeg('b7t.jpg', clYellow);
  ErzeugeJpeg('b7y.jpg', clFuchsia);
  FFrame.ZeigeBilder(FTemp, 7, 'CARE', 'Joe');

  CheckTrue(BildSlot(2).Visible, 'Buchstabe a in Image2');
  CheckEquals(FBilder + 'b7a.jpg', BildSlot(2).Hint);
  CheckTrue(BildSlot(3).Visible = False, 'fehlendes b bleibt unsichtbar');
  CheckTrue(BildSlot(4).Visible, 'Buchstabe c in Image4');
  CheckEquals(FBilder + 'b7c.jpg', BildSlot(4).Hint);
  CheckTrue(BildSlot(20).Visible, 'Buchstabe s in Image20');
  CheckEquals(FBilder + 'b7s.jpg', BildSlot(20).Hint);
  CheckTrue(BildSlot(21).Visible, 'Buchstabe t in Image21');
  CheckEquals(FBilder + 'b7t.jpg', BildSlot(21).Hint);
  CheckTrue(BildSlot(26).Visible, 'Image26 bleibt beim Eintritt sichtbar');
  CheckEquals(FBilder + 'b7y.jpg', BildSlot(26).Hint);
  CheckTrue(BildSlot(26).Picture.Graphic is TJPEGImage);
  CheckEquals('CARE Joe', FFrame.lblWert72.Caption);
  CheckTrue(BildSlot(2).Picture.Graphic is TJPEGImage);
end;

procedure TBilderGalerieTests.TestLeerePersonSetztSichtbarenZustandZurueck;
begin
  ErzeugeJpeg('b7a.jpg', clRed);
  FFrame.ZeigeBilder(FTemp, 7, 'CARE', 'Joe');
  FFrame.lblWert95.Caption := 'Auswahl bleibt';
  FFrame.ZeigeBilder(FTemp, 8, 'UTE', 'Comp');

  CheckFalse(BildSlot(2).Visible, 'kein Bild fuer Person 8');
  CheckEquals('', FFrame.lblWert98.Caption, 'erste Auswahl wird geloescht');
  CheckEquals('', FFrame.lblWert94.Caption, 'zweite Auswahl wird geloescht');
  CheckEquals('Auswahl bleibt', FFrame.lblWert95.Caption,
    'Label95 wird vom Original beim Eintritt nicht zurueckgesetzt');
  CheckEquals('UTE Comp', FFrame.lblWert72.Caption);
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
  CheckEquals(0, FFrageAnzahl, 'erster Klick loest keine Tauschfrage aus');
  CheckEquals('ausgew' + #228 + 'hlt:', FFrame.lblWert95.Caption);
  CheckEquals('Bild 1', FFrame.lblWert98.Caption);
  CheckEquals(FBilder + 'b7a.jpg*2', FFrame.lblWert96.Caption);
  CheckEquals('', FFrame.lblWert94.Caption);

  BildSlot(26).OnClick(BildSlot(26));
  CheckEquals(1, FFrageAnzahl, 'zweiter Klick fragt einmal nach');
  CheckEquals('Bild 1 und Bild 25 vertauschen ?', FFrageText);
  CheckEquals('', FFrame.lblWert98.Caption, 'abgelehnte Auswahl wird verworfen');
  CheckEquals('', FFrame.lblWert94.Caption, 'abgelehnte Auswahl wird verworfen');
end;

procedure TBilderGalerieTests.TestBilderBisYWerdenGeladen;
begin
  ErzeugeJpeg('b7t.jpg', clRed);
  ErzeugeJpeg('b7y.jpg', clBlue);
  FFrame.ZeigeBilder(FTemp, 7, 'CARE', 'Joe');
  CheckTrue(BildSlot(21).Visible, 'Buchstabe t wird Image21 zugeordnet');
  CheckEquals(FBilder + 'b7t.jpg', BildSlot(21).Hint);
  CheckTrue(BildSlot(26).Visible, 'Buchstabe y wird Image26 zugeordnet');
  CheckEquals(FBilder + 'b7y.jpg', BildSlot(26).Hint);
end;

procedure TBilderGalerieTests.TestTauschAblehnungLaesstDateienUnveraendert;
var
  vorherA, vorherB: AnsiString;
begin
  ErzeugeJpeg('b7a.jpg', clRed);
  ErzeugeJpeg('b7b.jpg', clBlue);
  FFrame.ZeigeBilder(FTemp, 7, 'CARE', 'Joe');
  FFrageAntwort := False;
  vorherA := DateiBytes(FBilder + 'b7a.jpg');
  vorherB := DateiBytes(FBilder + 'b7b.jpg');

  BildSlot(2).OnClick(BildSlot(2));
  BildSlot(3).OnClick(BildSlot(3));

  Check(vorherA = DateiBytes(FBilder + 'b7a.jpg'), 'Datei a bleibt bytegleich');
  Check(vorherB = DateiBytes(FBilder + 'b7b.jpg'), 'Datei b bleibt bytegleich');
  CheckEquals(0, FAktualisierungAnzahl, 'bei Nein kein Refresh-Callback');
  CheckEquals('', FFrame.lblWert98.Caption, 'Auswahl nach Nein zurueckgesetzt');
  CheckEquals('', FFrame.lblWert94.Caption, 'Auswahl nach Nein zurueckgesetzt');
end;

procedure TBilderGalerieTests.TestTauschBestaetigungSchreibtBeideDateienUndMeldetRefresh;
var
  dateiA, dateiB: string;
begin
  dateiA := FBilder + 'b7a.jpg';
  dateiB := FBilder + 'b7b.jpg';
  ErzeugeJpeg('b7a.jpg', clRed);
  ErzeugeJpeg('b7b.jpg', clBlue);
  FFrame.ZeigeBilder(FTemp, 7, 'CARE', 'Joe');
  FFrageAntwort := True;

  BildSlot(2).OnClick(BildSlot(2));
  BildSlot(3).OnClick(BildSlot(3));

  CheckEquals(1, FFrageAnzahl, 'eine Bestaetigungsfrage');
  CheckEquals(1, FAktualisierungAnzahl,
    'nach erfolgreichem Tausch wird das Host-Hauptbild aktualisiert');
  CheckEquals(dateiB, FAktualisierungsDatei,
    'zweite Bilddatei wird wie im Original im Hauptbild angezeigt');
  Check(FAktualisierungsSender = FFrame,
    'Frame meldet den erfolgreichen Tausch an den Host');
  CheckTrue(FileExists(dateiA) and FileExists(dateiB), 'beide Bilddateien bleiben vorhanden');
  CheckTrue(BlauDominant(dateiA), 'zweites Bild wird in erste Datei geschrieben');
  CheckTrue(RotDominant(dateiB), 'erstes Bild wird in zweite Datei geschrieben');
  CheckTrue(BildSlot(2).Visible and BildSlot(3).Visible,
    'Galerie wird nach dem Tausch neu geladen');
  CheckEquals('', FFrame.lblWert98.Caption, 'Auswahl nach Tausch zurueckgesetzt');
  CheckEquals('', FFrame.lblWert94.Caption, 'Auswahl nach Tausch zurueckgesetzt');
end;

procedure TBilderGalerieTests.TestDerselbeBildslotWirdAlsZweiterKlickGewertet;
begin
  BildSlot(2).Hint := FBilder + 'b7a.jpg';
  BildSlot(2).OnClick(BildSlot(2));
  BildSlot(2).OnClick(BildSlot(2));
  CheckEquals(1, FFrageAnzahl, 'Original wertet denselben Slot als zweite Auswahl');
  CheckEquals('', FFrame.lblWert98.Caption,
    'gleicher Slot wird erneut als zweiter Klick gewertet und Auswahl geloescht');
  CheckEquals('', FFrame.lblWert94.Caption);
end;

procedure TBilderGalerieTests.TestZweiteAuswahlOhneHandlerWirdZurueckgesetzt;
begin
  { Ohne Abonnent bleibt die VM-Antwort False (Original: kein Callback). }
  FVM.AktionFrage.Abbestellen(TauschFragen);
  BildSlot(2).Hint := FBilder + 'b7a.jpg';
  BildSlot(3).Hint := FBilder + 'b7b.jpg';
  BildSlot(2).OnClick(BildSlot(2));
  BildSlot(3).OnClick(BildSlot(3));
  CheckEquals('', FFrame.lblWert98.Caption, 'kein Handler laesst keine halbe Auswahl stehen');
  CheckEquals('', FFrame.lblWert94.Caption, 'kein Handler laesst keine halbe Auswahl stehen');
end;

initialization
  RegisterTest(TBilderGalerieTests.Suite);

end.
