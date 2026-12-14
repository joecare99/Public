unit TestBilderGalerieVM;

{ W3-Zielarchitektur Schritt 7: reine ViewModel-Gates der Bildergalerie.
  Kein BDE, kein Form1, keine Produktivdaten: jede Testinstanz erzeugt ihre
  JPEGs in einem eigenen TEMP-Verzeichnis und prueft die Regeln sowie die
  Kette ueber die neutralen Abonnentenlisten. }

interface

uses
  TestFramework, SysUtils, Classes, Windows, Forms, Controls, Graphics, ExtCtrls, JPEG,
  AHNBilderGalerie, AHNBilderGalerieSignale, AHNBilderGalerieVM;

type
  TBilderGalerieVMTests = class(TTestCase)
  private
    FTemp: string;
    FBilder: string;
    FFrame: TBilderGalerieFrame;
    FVM: TBilderGalerieViewModel;
    FKontext: TBilderGalerieKontextListe;
    FVerlassen: TBilderGalerieVerlassenListe;
    FFrageAnzahl: Integer;
    FFrageText: string;
    FFrageAntwort: Boolean;
    FAnzeigeAnzahl: Integer;
    FAnzeigeDatei: string;
    FAnzeigeSender: TObject;
    procedure ErzeugeJpeg(const AName: string; AFarbe: TColor);
    function FrageEingetroffen(Sender: TObject; const AFrage: string): Boolean;
    procedure AnzeigeEingetroffen(Sender: TObject; const ADatei: string);
    procedure LoescheTestOrdner;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestUeberschriftRegel;
    procedure TestBilderArrayHistorischeSlots;
    procedure TestFrageTextNenntBeideAuswahlen;
    procedure TestKontextMeldungErreichtView;
    procedure TestRueckwegFrageTauschUndAnzeige;
    procedure TestViewModelBestelltSichVorDestroyAb;
  end;

implementation

procedure TBilderGalerieVMTests.ErzeugeJpeg(const AName: string; AFarbe: TColor);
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

function TBilderGalerieVMTests.FrageEingetroffen(Sender: TObject;
  const AFrage: string): Boolean;
begin
  Inc(FFrageAnzahl);
  FFrageText := AFrage;
  Result := FFrageAntwort;
end;

procedure TBilderGalerieVMTests.AnzeigeEingetroffen(Sender: TObject;
  const ADatei: string);
begin
  Inc(FAnzeigeAnzahl);
  FAnzeigeDatei := ADatei;
  FAnzeigeSender := Sender;
end;

procedure TBilderGalerieVMTests.LoescheTestOrdner;
var
  suche: TSearchRec;
begin
  if (FBilder <> '') and
     (FindFirst(FBilder + '*.*', faAnyFile, suche) = 0) then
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
    RemoveDir(ExcludeTrailingPathDelimiter(FTemp));
end;

procedure TBilderGalerieVMTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FTemp := IncludeTrailingPathDelimiter(GetEnvironmentVariable('TEMP')) +
    'AHNWin_BilderVM_' + IntToStr(GetTickCount) + '_' +
    IntToStr(GetCurrentThreadId) + '\';
  FBilder := FTemp + 'Bilder\';
  if not ForceDirectories(FBilder) then
    raise Exception.Create('Kann VM-Testverzeichnis nicht anlegen: ' + FBilder);
  FFrageAntwort := False;
  FFrageAnzahl := 0;
  FFrageText := '';
  FAnzeigeAnzahl := 0;
  FAnzeigeDatei := '';
  FAnzeigeSender := nil;
  FFrame := TBilderGalerieFrame.Create(nil);
  FKontext := TBilderGalerieKontextListe.Create;
  FVerlassen := TBilderGalerieVerlassenListe.Create;
  FVM := TBilderGalerieViewModel.Create(0);
  FVM.AbonniereKontext(FKontext);
  FVM.AbonniereVerlassen(FVerlassen);
  FVM.AbonniereKlick(FFrame.KlickEreignisse);
  FFrame.VerbindeViewModel(FVM);
  FVM.AktionFrage.Abonnieren(FrageEingetroffen);
  FVM.AktionAnzeige.Abonnieren(AnzeigeEingetroffen);
end;

procedure TBilderGalerieVMTests.TearDown;
begin
  FVM.AktionFrage.Abbestellen(FrageEingetroffen);
  FVM.AktionAnzeige.Abbestellen(AnzeigeEingetroffen);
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

procedure TBilderGalerieVMTests.TestUeberschriftRegel;
begin
  CheckEquals('CARE Joe', string(TBilderGalerieViewModel.Ueberschrift('CARE', 'Joe')));
  CheckEquals('UTE Comp', string(TBilderGalerieViewModel.Ueberschrift('UTE', 'Comp')));
end;

procedure TBilderGalerieVMTests.TestBilderArrayHistorischeSlots;
var
  bildDateien: TBilderGalerieBildArray;
begin
  ErzeugeJpeg('b7a.jpg', clRed);
  ErzeugeJpeg('b7c.jpg', clGreen);
  ErzeugeJpeg('b7y.jpg', clBlue);
  bildDateien := TBilderGalerieViewModel.BilderArray(FTemp, 7);
  CheckEquals(3, Length(bildDateien), 'nur vorhandene Dateien');
  CheckEquals(2, bildDateien[0].Slot, 'a -> Image2');
  CheckEquals(FBilder + 'b7a.jpg', bildDateien[0].Datei);
  CheckEquals(4, bildDateien[1].Slot, 'c -> Image4');
  CheckEquals(26, bildDateien[2].Slot, 'y -> Image26');
end;

procedure TBilderGalerieVMTests.TestFrageTextNenntBeideAuswahlen;
begin
  CheckEquals('Bild 1 und Bild 25 vertauschen ?',
    TBilderGalerieViewModel.FrageText(2, 26));
end;

procedure TBilderGalerieVMTests.TestKontextMeldungErreichtView;
var
  bild: TImage;
begin
  ErzeugeJpeg('b7a.jpg', clRed);
  FKontext.Melden(Self, FTemp, 7, 'CARE', 'Joe');
  CheckEquals('CARE Joe', FFrame.lblWert72.Caption,
    'VM baut den Ueberschriftentext, View setzt Label72');
  bild := FFrame.FindComponent('imgGalerie') as TImage;
  Check(bild.Visible, 'Bild a ist im Slot 2 sichtbar');
  CheckEquals(FBilder + 'b7a.jpg', bild.Hint);
end;

procedure TBilderGalerieVMTests.TestRueckwegFrageTauschUndAnzeige;
var
  dateiA, dateiB, bildA, bildB: string;
begin
  dateiA := FBilder + 'b7a.jpg';
  dateiB := FBilder + 'b7b.jpg';
  ErzeugeJpeg('b7a.jpg', clRed);
  ErzeugeJpeg('b7b.jpg', clBlue);
  FKontext.Melden(Self, FTemp, 7, 'CARE', 'Joe');
  FFrageAntwort := True;
  bildA := TImage(FFrame.FindComponent('imgGalerie')).Hint;
  bildB := TImage(FFrame.FindComponent('imgWert3')).Hint;
  FFrame.BildAngeklickt(FFrame.FindComponent('imgGalerie'));
  FFrame.BildAngeklickt(FFrame.FindComponent('imgWert3'));
  CheckEquals(1, FFrageAnzahl, 'genau eine Ja/Nein-Frage');
  CheckEquals('Bild 1 und Bild 2 vertauschen ?', FFrageText);
  CheckEquals(1, FAnzeigeAnzahl, 'ein Image1-Refresh');
  CheckEquals(bildB, FAnzeigeDatei, 'zweite Datei geht an den Host');
  Check(FFrame = TObject(FAnzeigeSender), 'Sender bleibt der Frame');
  CheckEquals(bildB, dateiB, 'Dateien unveraendert benannt');
  CheckTrue(FileExists(dateiA) and FileExists(dateiB));
  CheckEquals('', FFrame.lblWert98.Caption, 'Auswahl nach dem Tausch leer');
  CheckEquals('', FFrame.lblWert94.Caption, 'Auswahl nach dem Tausch leer');
end;

procedure TBilderGalerieVMTests.TestViewModelBestelltSichVorDestroyAb;
var
  vm: TBilderGalerieViewModel;
begin
  vm := TBilderGalerieViewModel.Create(0);
  vm.AbonniereKontext(FKontext);
  vm.AbonniereVerlassen(FVerlassen);
  vm.AbonniereKlick(FFrame.KlickEreignisse);
  Check(FKontext.Enthaelt(vm.KontextEingetroffen), 'vorher abonniert');
  Check(FVerlassen.Enthaelt(vm.VerlassenEingetroffen), 'vorher abonniert');
  Check(FFrame.KlickEreignisse.Enthaelt(vm.KlickEingetroffen), 'vorher abonniert');
  vm.Free;
  CheckFalse(FKontext.Enthaelt(vm.KontextEingetroffen), 'nach Destroy nicht mehr');
  CheckFalse(FVerlassen.Enthaelt(vm.VerlassenEingetroffen), 'nach Destroy nicht mehr');
  CheckFalse(FFrame.KlickEreignisse.Enthaelt(vm.KlickEingetroffen), 'nach Destroy nicht mehr');
end;

initialization
  RegisterTest(TBilderGalerieVMTests.Suite);

end.
