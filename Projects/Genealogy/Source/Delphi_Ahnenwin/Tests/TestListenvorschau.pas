unit TestListenvorschau;

interface

implementation

uses Windows, SysUtils, Classes, DB, DBClient, Graphics, Controls, ExtCtrls, StdCtrls, Forms,
  TestFramework, AHNListenvorschauDienst, AHNInterneBerichtOptionen,
  AHNDruckvorschau, AHNFokoBearbeiten,
  AHNFamilienblattParameter, AHNGlobals, AHNOrtslisteVorschauAusgabe,
  AHNTinyTafelVorschau, AHNImportExport, AHNAusgabezeilenVorschau,
  AHNListenText;

type
  TListenvorschauTests = class(TTestCase)
  private
    FAblauf: string;
    FDaten: TClientDataSet;
    FBindungFehlschlaegt: Boolean;
    FAusgabeVorEnde: Boolean;
    FAusgabeAenderungen: Integer;
    FAuswahlAufrufe: Integer;
    FAktuelleVorschau: TDruckvorschauForm;
    FAusgabeAufrufe: Integer;
    FFokoTimer: TTimer;
    FFokoEditor: TForm21;
    FFokoPhase: Integer;
    FFokoVorschauSichtbar: Boolean;
    FFokoFehler: string;
    FAlteAusgabe, FNeueAusgabe: TVorschauAusgabeeinstellungen;
    function DatenZurBindung: TDataSet;
    procedure Werkzeuge;
    procedure BerichtStandard;
    procedure VorschauStandard;
    procedure BerichtEinrichten(ADataSet: TDataSet;
      const ATitel, AUntertitel: string);
    procedure DatenOeffnen;
    procedure Vorbereiten;
    procedure FehlerBeiZweiterZeile(Sender: TDataSet);
    procedure BeobachteTextausgabe(Sender: TObject);
    procedure FehlerBeiZweiterTextausgabe(Sender: TObject);
    procedure ZurAuswahl(Sender: TObject);
    procedure AusgabeGeaendert(
      const AAlt, ANeu: TVorschauAusgabeeinstellungen);
    procedure FokoTimer(Sender: TObject);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestSchliessenBindenOeffnenInLegacyReihenfolge;
    procedure TestBindefehlerOeffnetDatenNicht;
    procedure TestFokoDruckOeffnetModaleVorschau;
    procedure TestDruckerpapierPrueftFormatUndAusrichtung;
    procedure TestDruckenOhneVorschauMeldetFehler;
    procedure TestOFBVorschauUebernimmtZeilenUndErhaeltPosition;
    procedure TestOFBVorschauLeereDatenUndBearbeitungszustand;
    procedure TestOFBVorschauPrueftDruckfelder;
    procedure TestListenschriftUndWerkzeuge;
    procedure TestFamilienblattVorschauwerkzeuge;
    procedure TestGeneratoroptionenUndWechsel;
    procedure TestAusgabeMeldetAenderungAnGenerator;
    procedure TestGrafikVorschauUndPDF;
    procedure TestGrafikVorschauFreiFormat;
    procedure TestOrtslistenGeneratorPasstSpaltenAn;
    procedure TestAusgabeNachSchliessenZurueckgesetzt;
    procedure TestVorfahrenlistenVorschauwerkzeuge;
    procedure TestVorfahrenlisteVorschauMitTitelUndMehrerenSeiten;
    procedure TestMehrfacheintraegeVorschauUebernimmtDaten;
    procedure TestAusgabezeilenVorschauBeiLeerenDaten;
    procedure TestTinyTafelVorschauAusgabezeilen;
    procedure TestTinyTafelVorschauwerkzeuge;
    procedure TestFamilienblattTextzeilen;
    procedure TestFamilienblattTextzeilenLesefehler;
    procedure TestFamilienblattTextzeilenAusgabefehler;
    procedure TestFamilienblattAusgabeNachEinlesen;
    procedure TestListenTextExport;
  end;

procedure TListenvorschauTests.TestListenTextExport;
var
  TempPfad, Dateiname: array[0..MAX_PATH] of Char;
  Eingabe: TStringList;
  Fehler: Boolean;

  function Dateiinhalt: AnsiString;
  var
    Datei: TFileStream;
  begin
    Datei := TFileStream.Create(Dateiname, fmOpenRead or fmShareDenyWrite);
    try
      SetLength(Result, Datei.Size);
      if Length(Result) > 0 then Datei.ReadBuffer(Result[1], Length(Result));
    finally
      Datei.Free;
    end;
  end;

begin
  Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
  Check(GetTempFileName(TempPfad, 'alt', 0, Dateiname) <> 0);
  Eingabe := TStringList.Create;
  try
    Eingabe.Add('Eintrag');
    Eingabe.Add('T' + #$F6 + 'lz');
    SchreibeListenText(Dateiname, 'Orte', Eingabe);
    CheckEquals('Orte'#13#10' '#13#10'Eintrag'#13#10'T'#$F6'lz'#13#10,
      Dateiinhalt);
    SchreibeListenText(Dateiname, 'Leer', nil);
    CheckEquals('Leer'#13#10' '#13#10, Dateiinhalt);
    Eingabe.Clear;
    Eingabe.Add('1'#9'Muster'#9'Anna'#9#9'1900');
    Eingabe.Add(#9#9#9#9);
    SchreibeSuchergebnisText(Dateiname, Eingabe);
    CheckEquals('1'#9'Muster'#9'Anna'#9#9'1900'#13#10#9#9#9#9#13#10,
      Dateiinhalt);
    Fehler := False;
    try
      SchreibeListenText(string(Dateiname) + '\unmoeglich.txt', 'Fehler', Eingabe);
    except
      on E: EInOutError do Fehler := True;
    end;
    Check(Fehler, 'Dateifehler wird weitergegeben');
  finally
    Eingabe.Free;
    DeleteFile(Dateiname);
  end;
end;

procedure TListenvorschauTests.SetUp;
begin
  inherited SetUp;
  FAblauf := '';
  FBindungFehlschlaegt := False;
  FDaten := TClientDataSet.Create(nil);
end;

procedure TListenvorschauTests.TearDown;
begin
  FDaten.Free;
  inherited TearDown;
end;

function TListenvorschauTests.DatenZurBindung: TDataSet;
begin
  FAblauf := FAblauf + 'Schliessen;';
  Result := FDaten;
end;

procedure TListenvorschauTests.Werkzeuge;
begin
  FAblauf := FAblauf + 'Werkzeuge;';
end;

procedure TListenvorschauTests.BerichtStandard;
begin
  FAblauf := FAblauf + 'BerichtStandard;';
end;

procedure TListenvorschauTests.VorschauStandard;
begin
  FAblauf := FAblauf + 'VorschauStandard;';
end;

procedure TListenvorschauTests.BerichtEinrichten(ADataSet: TDataSet;
  const ATitel, AUntertitel: string);
begin
  Check(ADataSet = FDaten, 'Die vorhandene Datenquelle wird weitergereicht');
  CheckEquals('Personenliste', ATitel);
  CheckEquals('Auswahl', AUntertitel);
  FAblauf := FAblauf + 'Binden;';
  if FBindungFehlschlaegt then
    raise Exception.Create('Bindefehler');
end;

procedure TListenvorschauTests.DatenOeffnen;
begin
  FAblauf := FAblauf + 'Oeffnen;';
end;

procedure TListenvorschauTests.Vorbereiten;
begin
  ListenvorschauVorbereiten('Personenliste', 'Auswahl', DatenZurBindung,
    Werkzeuge, BerichtStandard, VorschauStandard, BerichtEinrichten,
    DatenOeffnen);
end;

procedure TListenvorschauTests.ZurAuswahl(Sender: TObject);
begin
  Inc(FAuswahlAufrufe);
  ZeigeInterneBerichtOptionen(FAktuelleVorschau, nil);
end;

procedure TListenvorschauTests.AusgabeGeaendert(
  const AAlt, ANeu: TVorschauAusgabeeinstellungen);
begin
  Inc(FAusgabeAufrufe);
  FAlteAusgabe := AAlt;
  FNeueAusgabe := ANeu;
end;

procedure TListenvorschauTests.TestGrafikVorschauUndPDF;
var
  Vorschau: TDruckvorschauForm;
  Grafik: TMetafile;
  Zeichenflaeche: TMetafileCanvas;
  Bild: TImage;
  Foto: TBitmap;
  PDF: TStringList;
  Pfad: string;
  Name: array[0..MAX_PATH] of Char;
  Fehler: Boolean;
  Aktion: TCloseAction;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  Grafik := TMetafile.Create;
  Foto := TBitmap.Create;
  PDF := TStringList.Create;
  if GetTempFileName(PChar(GetEnvironmentVariable('TEMP')), 'agv', 0,
    Name) = 0 then
    RaiseLastOSError;
  Pfad := Name;
  try
    Grafik.Width := 500;
    Grafik.Height := 200;
    Vorschau.sbtWert3.Visible := True;
    Foto.Width := 20;
    Foto.Height := 20;
    Foto.Canvas.Brush.Color := clRed;
    Foto.Canvas.FillRect(Rect(0, 0, 20, 20));
    Zeichenflaeche := TMetafileCanvas.Create(Grafik, 0);
    try
      Zeichenflaeche.TextOut(20, 20, 'GRAFIKTEST');
      Zeichenflaeche.MoveTo(20, 50);
      Zeichenflaeche.LineTo(350, 50);
      Zeichenflaeche.StretchDraw(Rect(100, 60, 140, 100), Foto);
    finally
      Zeichenflaeche.Free;
    end;
    Vorschau.BereiteGrafikVorschauVor(Grafik, 'Grafiktest');
    Grafik.Free;
    Grafik := nil;
    CheckEquals(1, Vorschau.FamilienblattSeitenzahl);
    Bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    CheckEquals(1123, Bild.Picture.Bitmap.Width);
    CheckEquals(794, Bild.Picture.Bitmap.Height);
    Vorschau.hoch1.Click;
    CheckEquals(794, Bild.Picture.Bitmap.Width);
    CheckEquals(1123, Bild.Picture.Bitmap.Height);
    Vorschau.ExportiereFamilienblattPDF(Pfad);
    PDF.LoadFromFile(Pfad);
    Check(Pos('GRAFIKTEST', PDF.Text) > 0, 'Grafiktext im PDF');
    Check(Pos('/Subtype /Image', PDF.Text) > 0, 'Grafikbild im PDF');
    Check(Pos('/MediaBox [0 0 596 842]', PDF.Text) > 0,
      'PDF verwendet das gewaehlte Hochformat');
    Vorschau.SetzeVorschauPapierformat(True);
    CheckEquals(1123, Bild.Picture.Bitmap.Width);
    CheckEquals(1587, Bild.Picture.Bitmap.Height);
    Vorschau.ExportiereFamilienblattPDF(Pfad);
    PDF.LoadFromFile(Pfad);
    Check(Pos('/MediaBox [0 0 842 1190]', PDF.Text) > 0,
      'Grafik-PDF verwendet A3');
    Grafik := TMetafile.Create;
    Fehler := False;
    try
      Vorschau.BereiteGrafikVorschauVor(Grafik, 'Leer');
    except
      on E: Exception do Fehler := True;
    end;
    Check(Fehler, 'Leere Grafik wird abgewiesen');
    Vorschau.ExportiereFamilienblattPDF(Pfad);
    PDF.LoadFromFile(Pfad);
    Check(Pos('GRAFIKTEST', PDF.Text) > 0,
      'Fehlerhafte Grafik laesst bestehende Vorschau unveraendert');
    Aktion := caHide;
    Vorschau.FormClose(nil, Aktion);
    Check(Vorschau.sbtWert3.Visible,
      'Textwerkzeug wird nach der Grafikvorschau wiederhergestellt');
  finally
    if FileExists(Pfad) then DeleteFile(Pfad);
    PDF.Free;
    Foto.Free;
    Grafik.Free;
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestGrafikVorschauFreiFormat;
var
  Vorschau: TDruckvorschauForm;
  Grafik: TMetafile;
  Zeichenflaeche: TMetafileCanvas;
  Bild: TImage;
  PDF: TStringList;
  Pfad: string;
  Name: array[0..MAX_PATH] of Char;
  FreiBreite, FreiHoehe, PdfBreite, PdfHoehe: Integer;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  Grafik := TMetafile.Create;
  PDF := TStringList.Create;
  if GetTempFileName(PChar(GetEnvironmentVariable('TEMP')), 'agf', 0,
    Name) = 0 then
    RaiseLastOSError;
  Pfad := Name;
  try
    Grafik.Width := 500;
    Grafik.Height := 200;
    Zeichenflaeche := TMetafileCanvas.Create(Grafik, 0);
    try
      Zeichenflaeche.TextOut(20, 20, 'FREITEST');
      Zeichenflaeche.MoveTo(20, 50);
      Zeichenflaeche.LineTo(350, 50);
    finally
      Zeichenflaeche.Free;
    end;
    Vorschau.BereiteGrafikVorschauVor(Grafik, 'Freitest');
    Grafik.Free;
    Grafik := nil;
    Bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    Check(Vorschau.chkFrei.Visible, 'Freiformat ist bei der Grafik sichtbar');
    Check(not Vorschau.chkFrei.Checked);
    CheckEquals(1123, Bild.Picture.Bitmap.Width);
    CheckEquals(794, Bild.Picture.Bitmap.Height);
    Vorschau.chkFrei.Checked := True;
    Vorschau.chkFreiClick(nil);
    Check(Vorschau.chkFrei.Checked);
    FreiBreite := Bild.Picture.Bitmap.Width;
    FreiHoehe := Bild.Picture.Bitmap.Height;
    Check(FreiBreite > 0);
    Check(FreiHoehe > 0);
    Check(FreiBreite < 1123, 'Freiformat entspricht der Grafikgroesse');
    Vorschau.ExportiereFamilienblattPDF(Pfad);
    PDF.LoadFromFile(Pfad);
    PdfBreite := Round(FreiBreite * 72 / 96);
    PdfHoehe := Round(FreiHoehe * 72 / 96);
    Check(Pos('/MediaBox [0 0 ' + IntToStr(PdfBreite) + ' ' +
      IntToStr(PdfHoehe) + ']', PDF.Text) > 0,
      'Grafik-PDF verwendet das freie Format');
    Check(Pos('FREITEST', PDF.Text) > 0, 'Text im freien PDF');
    Vorschau.btnA3Click(nil);
    Check(not Vorschau.chkFrei.Checked, 'A3/A4 schaltet das Freiformat ab');
    CheckEquals(1587, Bild.Picture.Bitmap.Width);
    CheckEquals(1123, Bild.Picture.Bitmap.Height);
  finally
    if FileExists(Pfad) then DeleteFile(Pfad);
    PDF.Free;
    Grafik.Free;
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestAusgabeMeldetAenderungAnGenerator;
var
  Vorschau: TDruckvorschauForm;
  Zeilen: TStringList;
  Optionen: TPanel;
  Bild: TImage;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  Zeilen := TStringList.Create;
  try
    Zeilen.Add('Synthetische Zeile');
    Vorschau.BereiteListenVorschauVor('Liste', Zeilen, '', 2);
    Check(Vorschau.Optionen1.Visible and Vorschau.Optionen1.Enabled);
    Check(Vorschau.Seitenausrichtung1.Visible);
    Check(Vorschau.hoch1.Checked and not Vorschau.quer1.Checked);
    Optionen := TPanel.Create(Vorschau);
    Optionen.Parent := Vorschau.GeneratorOptionenHost;
    Vorschau.SetzeGeneratorOptionen(Optionen);
    FAusgabeAufrufe := 0;
    Vorschau.OnAusgabeeinstellungenGeaendert := AusgabeGeaendert;
    Bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    Vorschau.btnA3Click(nil);
    CheckEquals(1, FAusgabeAufrufe);
    Check(not FAlteAusgabe.A3 and FNeueAusgabe.A3);
    Check(not FNeueAusgabe.Querformat);
    CheckEquals(2, Vorschau.ListenSpalten);
    CheckEquals(1123, Bild.Picture.Bitmap.Width);
    Vorschau.quer1.Click;
    CheckEquals(2, FAusgabeAufrufe);
    Check(Vorschau.quer1.Checked and not Vorschau.hoch1.Checked);
    Check(FAlteAusgabe.A3 and FNeueAusgabe.A3);
    Check(not FAlteAusgabe.Querformat and FNeueAusgabe.Querformat);
    CheckEquals(1587, Bild.Picture.Bitmap.Width);
    Vorschau.EntferneGeneratorOptionen;
    Vorschau.hoch1.Click;
    Check(Vorschau.hoch1.Checked and not Vorschau.quer1.Checked);
    CheckEquals(2, FAusgabeAufrufe);
  finally
    Zeilen.Free;
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestOrtslistenGeneratorPasstSpaltenAn;
var
  Vorschau: TDruckvorschauForm;
  Zeilen: TStringList;
  AusgabeGeaendert: TAusgabeeinstellungenGeaendert;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  Zeilen := TStringList.Create;
  try
    Zeilen.Add('Synthetische Zeile');
    Vorschau.BereiteListenVorschauVor('Ortsliste', Zeilen, '', 2);
    KonfiguriereOrtslistenVorschau(Vorschau, 2, AusgabeGeaendert);
    ZeigeInterneBerichtOptionen(Vorschau, nil, AusgabeGeaendert);
    Vorschau.btnA3Click(nil);
    CheckEquals(3, Vorschau.ListenSpalten);
    Vorschau.btnA3Click(nil);
    CheckEquals(2, Vorschau.ListenSpalten);

    Vorschau.SetzeListenSpaltenFuerLayout(3);
    Vorschau.btnA3Click(nil);
    CheckEquals(4, Vorschau.ListenSpalten);
    Vorschau.btnA3Click(nil);
    CheckEquals(3, Vorschau.ListenSpalten);
  finally
    Zeilen.Free;
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestAusgabeNachSchliessenZurueckgesetzt;
var
  Vorschau: TDruckvorschauForm;
  Zeilen: TStringList;
  Bild: TImage;
  Aktion: TCloseAction;
  AlterFilter, AlteSeiten: Integer;
  AlterModus: string;
begin
  AlterFilter := gJahresFilter;
  AlteSeiten := gSeitenZahl;
  AlterModus := gModus;
  Vorschau := TDruckvorschauForm.Create(nil);
  Zeilen := TStringList.Create;
  try
    gJahresFilter := 0;
    Zeilen.Add('Synthetische Zeile');
    Vorschau.BereiteListenVorschauVor('Liste', Zeilen, '', 3);
    ZeigeInterneBerichtOptionen(Vorschau, nil);
    Vorschau.btnA3Click(nil);
    Vorschau.SetzeVorschauAusrichtung(True);
    Aktion := caHide;
    Vorschau.FormClose(nil, Aktion);
    Vorschau.BereiteListenVorschauVor('Neue Liste', Zeilen, '', 3);
    Bild := Vorschau.FindComponent('FamilienblattVorschauBild') as TImage;
    CheckEquals(794, Bild.Picture.Bitmap.Width);
    CheckEquals(1123, Bild.Picture.Bitmap.Height);
    CheckEquals(3, Vorschau.ListenSpalten);
    CheckEquals('A 3', Vorschau.btnA3.Caption);
  finally
    Zeilen.Free;
    Vorschau.Free;
    gJahresFilter := AlterFilter;
    gSeitenZahl := AlteSeiten;
    gModus := AlterModus;
  end;
end;

procedure TListenvorschauTests.TestGeneratoroptionenUndWechsel;
const
  Stringfelder: array[0..13] of string =
    ('name', 'gebtag', 'gebmonat', 'gebjahr', 'gebort', 'sttag',
     'stmonat', 'stjahr', 'stort', 'htag', 'hmonat', 'hjahr', 'hort',
     'hname');
var
  Vorschau: TDruckvorschauForm;
  SuchDaten: TClientDataSet;
  Zeilen: TStringList;
  Optionen: TComponent;
  Auswahl, Format: TButton;
  EigeneOptionen, FremdeOptionen: TPanel;
  AlteHoehe, Grenze, AlterZoom, AlteSeiten: Integer;
  Abgewiesen: Boolean;
  i: Integer;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  Zeilen := TStringList.Create;
  try
    FAktuelleVorschau := Vorschau;
    FAuswahlAufrufe := 0;
    Zeilen.Add('Synthetische Zeile');
    Vorschau.BereiteListenVorschauVor('Liste', Zeilen, '', 3);
    AlteHoehe := Vorschau.panWert2.Height;
    AlterZoom := Vorschau.VorschauZoom;
    AlteSeiten := Vorschau.FamilienblattSeitenzahl;
    ZeigeInterneBerichtOptionen(Vorschau, ZurAuswahl);
    Optionen := Vorschau.FindComponent('InterneBerichtOptionen');
    Check(Optionen is TPanel);
    Check(TPanel(Optionen).Parent = Vorschau.GeneratorOptionenHost);
    Check(Vorschau.GeneratorOptionenHost.Visible);
    CheckEquals(AlteHoehe, Vorschau.panWert2.Height);
    Check(Vorschau.GeneratorOptionenHost.Left >=
      Vorschau.sbtWert1.Left + Vorschau.sbtWert1.Width);
    Check(Vorschau.GeneratorOptionenHost.Left +
      Vorschau.GeneratorOptionenHost.Width <= Vorschau.panWert2.ClientWidth);
    CheckEquals('Zoom (%)', Vorschau.lblZoom.Caption);
    Check(Vorschau.lblZoom.Top + Vorschau.lblZoom.Height <= Vorschau.SpinEdit1.Top);
    CheckEquals(Vorschau.SpinEdit1.Left, Vorschau.lblZoom.Left);
    Auswahl := Optionen.FindComponent('GeneratorAuswahl') as TButton;
    Grenze := Vorschau.sbtWert1.Left + Vorschau.sbtWert1.Width + 8 +
      TPanel(Optionen).Constraints.MinWidth + 4 +
      Vorschau.panWert2.Width - Vorschau.panWert2.ClientWidth;
    Vorschau.ClientWidth := Grenze - 1;
    CheckEquals(AlteHoehe + 36, Vorschau.panWert2.Height);
    Vorschau.ClientWidth := Grenze;
    CheckEquals(AlteHoehe, Vorschau.panWert2.Height);
    Vorschau.ClientWidth := 600;
    CheckEquals(AlteHoehe + 36, Vorschau.panWert2.Height);
    CheckEquals(0, Vorschau.GeneratorOptionenHost.Left);
    Check(Vorschau.GeneratorOptionenHost.Top >=
      Vorschau.sbtWert1.Top + Vorschau.sbtWert1.Height);
    Check(Auswahl.Left + Auswahl.Width <= TPanel(Optionen).ClientWidth);
    CheckEquals(Vorschau.panWert2.Height, Vorschau.shpWert1.Top);
    CheckEquals(AlterZoom, Vorschau.VorschauZoom);
    CheckEquals(AlteSeiten, Vorschau.FamilienblattSeitenzahl);
    Vorschau.ClientWidth := 900;
    CheckEquals(AlteHoehe, Vorschau.panWert2.Height);
    Check(Vorschau.GeneratorOptionenHost.Left >=
      Vorschau.sbtWert1.Left + Vorschau.sbtWert1.Width);
    CheckEquals(Vorschau.panWert2.Height, Vorschau.shpWert1.Top);
    Check(not Vorschau.btnA.Visible and Vorschau.btnA3.Visible);
    Check(Vorschau.sbtWert2.Parent = Vorschau.panWert2);
    Format := Vorschau.btnA3;
    Check(Format.Parent = Vorschau.panWert2);
    Check(Auswahl.Visible);
    Vorschau.SetzeVorschauAusrichtung(True);
    CheckEquals(3, Vorschau.ListenSpalten);
    Format.Click;
    CheckEquals(3, Vorschau.ListenSpalten);
    CheckEquals('A 4', Vorschau.btnA3.Caption);
    Format.Click;
    CheckEquals(3, Vorschau.ListenSpalten);
    CheckEquals('A 3', Vorschau.btnA3.Caption);
    Vorschau.SetzeListenSpaltenFuerLayout(2);
    Format.Click;
    CheckEquals(2, Vorschau.ListenSpalten);
    Format.Click;
    CheckEquals(2, Vorschau.ListenSpalten);
    Vorschau.SetzeListenSpaltenFuerLayout(1);
    Format.Click;
    CheckEquals(1, Vorschau.ListenSpalten);
    Format.Click;
    CheckEquals(1, Vorschau.ListenSpalten);
    Auswahl.Click;
    CheckEquals(1, FAuswahlAufrufe);
    Check(not Auswahl.Visible);
    Check(Optionen = Vorschau.FindComponent('InterneBerichtOptionen'));
    Vorschau.ClientWidth := 700;
    CheckEquals(AlteHoehe, Vorschau.panWert2.Height);
    ZeigeInterneBerichtOptionen(Vorschau, ZurAuswahl);
    CheckEquals(AlteHoehe + 36, Vorschau.panWert2.Height);
    Check(Auswahl.Visible);
    ZeigeInterneBerichtOptionen(Vorschau, nil);
    CheckEquals(AlteHoehe, Vorschau.panWert2.Height);
    Check(not Auswahl.Visible);
    SuchDaten := TClientDataSet.Create(nil);
    try
      SuchDaten.FieldDefs.Add('nummer', ftInteger);
      for i := Low(Stringfelder) to High(Stringfelder) do
        SuchDaten.FieldDefs.Add(Stringfelder[i], ftString, 64);
      SuchDaten.CreateDataSet;
      SuchDaten.Append;
      SuchDaten.FieldByName('nummer').AsInteger := 1;
      SuchDaten.FieldByName('name').AsString := 'Globaler Treffer';
      SuchDaten.Post;
      Vorschau.BereiteGlobaleSucheVorschauVor(SuchDaten, 'Globale Suche',
        'Nr.       Name geb.am in ...');
    finally
      SuchDaten.Free;
    end;
    Check(not Vorschau.GeneratorOptionenHost.Visible);
    CheckEquals(AlteHoehe, Vorschau.panWert2.Height);
    Check(not Vorschau.btnA.Visible and Vorschau.btnA3.Visible);
    Check(Vorschau.FamilienblattVorschauAktiv);
    Check(Vorschau.FamilienblattSeitenzahl > 0);
    ZeigeInterneBerichtOptionen(Vorschau, nil);
    Check(not Auswahl.Visible);
    EigeneOptionen := TPanel.Create(Vorschau);
    EigeneOptionen.Parent := Vorschau.GeneratorOptionenHost;
    Vorschau.SetzeGeneratorOptionen(EigeneOptionen);
    Check(EigeneOptionen.Visible);
    Check(not TPanel(Optionen).Visible);
    FremdeOptionen := TPanel.Create(nil);
    try
      FremdeOptionen.Parent := Vorschau.GeneratorOptionenHost;
      Abgewiesen := False;
      try
        Vorschau.SetzeGeneratorOptionen(FremdeOptionen);
      except
        on E: Exception do
          Abgewiesen := True;
      end;
      Check(Abgewiesen);
      Check(EigeneOptionen.Visible);
    finally
      FremdeOptionen.Free;
    end;
    Vorschau.EntferneGeneratorOptionen;
    CheckEquals(AlteHoehe, Vorschau.panWert2.Height);
    Check(not EigeneOptionen.Visible);
  finally
    FAktuelleVorschau := nil;
    Zeilen.Free;
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestSchliessenBindenOeffnenInLegacyReihenfolge;
begin
  Vorbereiten;
  CheckEquals('Schliessen;Werkzeuge;BerichtStandard;VorschauStandard;Binden;Oeffnen;',
    FAblauf);
end;

procedure TListenvorschauTests.TestBindefehlerOeffnetDatenNicht;
begin
  FBindungFehlschlaegt := True;
  try
    Vorbereiten;
  except
    on E: Exception do
    begin
      CheckEquals('Bindefehler', E.Message);
      CheckEquals('Schliessen;Werkzeuge;BerichtStandard;VorschauStandard;Binden;',
        FAblauf);
      Exit;
    end;
  end;
  Fail('Der Dienst muss den Bindefehler weitergeben');
end;

procedure TListenvorschauTests.FokoTimer(Sender: TObject);
begin
  if FFokoPhase = 0 then
  begin
    FFokoPhase := 1;
    try
      FFokoEditor.sbtDruckenClick(nil);
    except
      on E: Exception do FFokoFehler := E.Message;
    end;
    FFokoTimer.Enabled := False;
    FFokoEditor.ModalResult := mrOk;
  end
  else
  begin
    FFokoTimer.Enabled := False;
    FFokoVorschauSichtbar := DruckvorschauForm.Visible and
      DruckvorschauForm.FamilienblattVorschauAktiv and
      (DruckvorschauForm.FamilienblattSeitenzahl > 0) and
      not DruckvorschauForm.sbtWert3.Visible and (gModus = 'FOKO') and
      ((DruckvorschauForm.FindComponent('FamilienblattVorschauBild') as TImage)
        .Picture.Bitmap.Width = 794) and
      ((DruckvorschauForm.FindComponent('FamilienblattVorschauBild') as TImage)
        .Picture.Bitmap.Height = 1123);
    DruckvorschauForm.Close;
  end;
end;

procedure TListenvorschauTests.TestFokoDruckOeffnetModaleVorschau;
const
  Felder: array[0..8] of string =
    ('NAME', 'BEKENN', 'STAAT', 'PLZ_KZ', 'ORT', 'TER', 'MK', 'VON', 'BIS');
var
  AlteVorschau: TDruckvorschauForm;
  Quelle: TDataSource;
  AlterModus: string;
  AlterFilter, AlteSeiten, i: Integer;
  Abgewiesen: Boolean;
begin
  for i := 0 to 8 do
    FDaten.FieldDefs.Add(Felder[i], ftString, 64);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['Alpha', 'ev', 'DE', '12345', 'Koblenz',
    'ABC', '12', '1700', '1900']);
  AlteVorschau := DruckvorschauForm;
  AlterModus := gModus;
  AlterFilter := gJahresFilter;
  AlteSeiten := gSeitenZahl;
  DruckvorschauForm := TDruckvorschauForm.Create(nil);
  FFokoEditor := TForm21.Create(nil);
  Quelle := TDataSource.Create(nil);
  FFokoTimer := TTimer.Create(nil);
  try
    Quelle.DataSet := FDaten;
    FFokoEditor.dbgFoko.DataSource := Quelle;
    gJahresFilter := 0;
    gModus := 'vorher';
    FFokoPhase := 0;
    FFokoVorschauSichtbar := False;
    FFokoFehler := '';
    FFokoTimer.Interval := 50;
    FFokoTimer.OnTimer := FokoTimer;
    FFokoTimer.Enabled := True;
    FFokoEditor.ShowModal;
    CheckEquals('', FFokoFehler);
    Check(FFokoVorschauSichtbar,
      'Die Vorschau muss aus dem modalen FOKO-Editor sichtbar sein');
    CheckEquals('vorher', gModus);
    CheckEquals('Alpha', FDaten.FieldByName('NAME').AsString);
    Check(DruckvorschauForm.sbtWert3.Visible);
    FDaten.Edit;
    FDaten.FieldByName('NAME').AsString := 'Unfertig';
    Abgewiesen := False;
    try
      FFokoEditor.sbtDruckenClick(nil);
    except
      on E: Exception do Abgewiesen := True;
    end;
    Check(Abgewiesen);
    Check(FDaten.State = dsEdit);
    CheckEquals('Unfertig', FDaten.FieldByName('NAME').AsString);
    Check(not DruckvorschauForm.Visible);
    FDaten.Cancel;
  finally
    FFokoTimer.Free;
    FFokoEditor.Free;
    Quelle.Free;
    DruckvorschauForm.Free;
    DruckvorschauForm := AlteVorschau;
    gModus := AlterModus;
    gJahresFilter := AlterFilter;
    gSeitenZahl := AlteSeiten;
  end;
end;

procedure TListenvorschauTests.TestDruckenOhneVorschauMeldetFehler;
var
  Vorschau: TDruckvorschauForm;
  Abgewiesen: Boolean;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    Abgewiesen := False;
    try
      Vorschau.Drucken1Click;
    except
      on E: Exception do
      begin
        Abgewiesen := True;
        CheckEquals('Es ist keine Druckvorschau verfuegbar.', E.Message);
      end;
    end;
    Check(Abgewiesen);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestDruckerpapierPrueftFormatUndAusrichtung;
begin
  Check(TDruckerPapierEinstellung.PapierformatStimmt(4961, 7016, 600, 600,
    False, False));
  Check(TDruckerPapierEinstellung.PapierformatStimmt(7016, 4961, 600, 600,
    False, True));
  Check(TDruckerPapierEinstellung.PapierformatStimmt(7016, 9921, 600, 600,
    True, False));
  Check(TDruckerPapierEinstellung.PapierformatStimmt(9921, 7016, 600, 600,
    True, True));
  Check(not TDruckerPapierEinstellung.PapierformatStimmt(4961, 7016,
    600, 600, True, False));
  Check(not TDruckerPapierEinstellung.PapierformatStimmt(7016, 4961,
    600, 600, False, False));
  Check(not TDruckerPapierEinstellung.PapierformatStimmt(4961, 7016,
    0, 600, False, False));
end;

procedure TListenvorschauTests.TestOFBVorschauUebernimmtZeilenUndErhaeltPosition;
var
  Vorschau: TDruckvorschauForm;
  i, AlteSeiten: Integer;
  TempPfad, TempDatei: array[0..MAX_PATH - 1] of Char;
  PDF: TStringList;
begin
  FDaten.FieldDefs.Add('Nm', ftString, 20);
  FDaten.FieldDefs.Add('Zeile', ftString, 250);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['', 'FAMILIEN']);
  FDaten.AppendRecord(['1', 'Erste Person' + #13#10 + 'Weitere Angaben']);
  for i := 2 to 150 do
    FDaten.AppendRecord([IntToStr(i), 'Person ' + IntToStr(i)]);
  FDaten.RecNo := 2;
  AlteSeiten := gSeitenZahl;
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    BereiteOFBVorschauVor(Vorschau, FDaten, 'Auswahl', 'OFB');
    Check(Vorschau.ListenVorschauAktiv);
    CheckEquals('OFB', Vorschau.ListenTitel);
    CheckEquals('Auswahl', Vorschau.ListenUntertitel);
    CheckEquals(151, Vorschau.ListenZeilen.Count);
    CheckEquals('FAMILIEN', Vorschau.ListenZeilen[0]);
    CheckEquals('1  Erste Person' + #13#10 + 'Weitere Angaben',
      Vorschau.ListenZeilen[1]);
    CheckEquals('150  Person 150', Vorschau.ListenZeilen[150]);
    CheckEquals(2, FDaten.RecNo);
    Check(gSeitenZahl > 1, 'Mehrere Seiten werden erzeugt');
    Check(Vorschau.sbtWert6.Visible and Vorschau.sbtWert6.Enabled);
    Vorschau.btnA3Click(nil);
    CheckEquals(1, Vorschau.ListenSpalten);
    CheckEquals(1123, (Vorschau.FindComponent(
      'FamilienblattVorschauBild') as TImage).Picture.Bitmap.Width);
    CheckEquals('150  Person 150', Vorschau.ListenZeilen[150]);
    Check(GetTempPath(Length(TempPfad), TempPfad) > 0);
    Check(GetTempFileName(TempPfad, 'ofb', 0, TempDatei) <> 0);
    PDF := TStringList.Create;
    try
      Vorschau.ExportiereFamilienblattPDF(TempDatei);
      PDF.LoadFromFile(TempDatei);
      Check(Pos('/MediaBox [0 0 842 1190]', PDF.Text) > 0);
      Check(Pos('Person 150', PDF.Text) > 0);
    finally
      PDF.Free;
      DeleteFile(TempDatei);
    end;
    FDaten.Edit;
    FDaten.FieldByName('Zeile').AsString := 'Geaendert';
    FDaten.Post;
    CheckEquals('1  Erste Person' + #13#10 + 'Weitere Angaben',
      Vorschau.ListenZeilen[1]);
  finally
    Vorschau.Free;
    gSeitenZahl := AlteSeiten;
  end;
end;

procedure TListenvorschauTests.TestOFBVorschauLeereDatenUndBearbeitungszustand;
var
  Vorschau: TDruckvorschauForm;
  Abgewiesen: Boolean;
  AlteSeiten: Integer;
begin
  FDaten.FieldDefs.Add('Nm', ftString, 20);
  FDaten.FieldDefs.Add('Zeile', ftString, 250);
  FDaten.CreateDataSet;
  AlteSeiten := gSeitenZahl;
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    BereiteOFBVorschauVor(Vorschau, FDaten, '', 'OFB');
    CheckEquals('Keine Eintraege.', Vorschau.ListenZeilen[0]);
    FDaten.Append;
    FDaten.FieldByName('Zeile').AsString := 'Nicht gespeichert';
    Abgewiesen := False;
    try
      BereiteOFBVorschauVor(Vorschau, FDaten, '', 'OFB');
    except
      on E: Exception do
        Abgewiesen := True;
    end;
    Check(Abgewiesen);
    Check(FDaten.State = dsInsert);
    CheckEquals('Keine Eintraege.', Vorschau.ListenZeilen[0]);
    FDaten.Cancel;
  finally
    Vorschau.Free;
    gSeitenZahl := AlteSeiten;
  end;
end;

procedure TListenvorschauTests.TestOFBVorschauPrueftDruckfelder;
var
  Vorschau: TDruckvorschauForm;
  Abgewiesen: Boolean;
begin
  FDaten.FieldDefs.Add('Nm', ftString, 20);
  FDaten.CreateDataSet;
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    Abgewiesen := False;
    try
      BereiteOFBVorschauVor(Vorschau, FDaten, '', 'OFB');
    except
      on E: Exception do
      begin
        Abgewiesen := True;
        CheckEquals('Die OFB-Druckfelder fehlen.', E.Message);
      end;
    end;
    Check(Abgewiesen);
    Check(not FDaten.ControlsDisabled);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestMehrfacheintraegeVorschauUebernimmtDaten;
var
  Vorschau: TDruckvorschauForm;
  AlteSeiten: Integer;
  Abgewiesen: Boolean;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['(1) MUSTER Person']);
  FDaten.AppendRecord(['(2) MUSTER Person']);
  FDaten.Last;
  AlteSeiten := gSeitenZahl;
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    BereiteAusgabezeilenVorschauVor(Vorschau, FDaten, 'Mehrfacheintraege',
      'Name, Vorname gleich');
    CheckEquals(2, FDaten.RecNo);
    CheckEquals(2, Vorschau.ListenZeilen.Count);
    CheckEquals('(1) MUSTER Person', Vorschau.ListenZeilen[0]);
    CheckEquals('(2) MUSTER Person', Vorschau.ListenZeilen[1]);
    CheckEquals('Name, Vorname gleich', Vorschau.ListenUntertitel);
    FDaten.Edit;
    FDaten.FieldByName('zeile').AsString := 'Ungespeichert';
    Abgewiesen := False;
    try
      BereiteAusgabezeilenVorschauVor(Vorschau, FDaten, 'Anderer Titel', '');
    except
      on E: Exception do Abgewiesen := True;
    end;
    Check(Abgewiesen);
    Check(FDaten.State = dsEdit);
    CheckEquals('(2) MUSTER Person', Vorschau.ListenZeilen[1]);
    FDaten.Cancel;
  finally
    Vorschau.Free;
    gSeitenZahl := AlteSeiten;
  end;
end;

procedure TListenvorschauTests.TestAusgabezeilenVorschauBeiLeerenDaten;
var
  Vorschau: TDruckvorschauForm;
  AlteSeiten: Integer;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  FDaten.CreateDataSet;
  AlteSeiten := gSeitenZahl;
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    BereiteAusgabezeilenVorschauVor(Vorschau, FDaten, 'Quellenliste', '');
    CheckEquals('Keine Eintraege.', Vorschau.ListenZeilen[0]);
    CheckEquals(1, Vorschau.FamilienblattSeitenzahl);
  finally
    Vorschau.Free;
    gSeitenZahl := AlteSeiten;
  end;
end;

procedure TListenvorschauTests.TestListenschriftUndWerkzeuge;
var
  Vorschau: TDruckvorschauForm;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    Vorschau.lblSchriftart.Visible := False;
    Vorschau.btnA.Visible := False;
    Vorschau.sbtWert3.Visible := False;
    Vorschau.sbtWert6.Visible := True;
    Vorschau.btnA3.Visible := False;
    Vorschau.btnA.Enabled := False;
    Vorschau.sbtWert3.Enabled := False;
    Vorschau.sbtWert6.Enabled := True;
    Vorschau.ZeigeListenschriftUndWerkzeuge;
    Check(Vorschau.lblSchriftart.Visible);
    Check(Vorschau.btnA.Visible);
    Check(Vorschau.sbtWert3.Visible);
    Check(not Vorschau.sbtWert6.Visible);
    Check(not Vorschau.btnA3.Visible);
    Check(not Vorschau.btnA.Enabled);
    Check(not Vorschau.sbtWert3.Enabled);
    Check(Vorschau.sbtWert6.Enabled);

    Vorschau.btnA3.Visible := True;
    Vorschau.ZeigeListenschriftUndWerkzeuge;
    Check(Vorschau.lblSchriftart.Visible and Vorschau.btnA.Visible);
    Check(Vorschau.sbtWert3.Visible and not Vorschau.sbtWert6.Visible);
    Check(Vorschau.btnA3.Visible);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattVorschauwerkzeuge;
var
  Vorschau: TDruckvorschauForm;
  Zeilen: TStringList;
  Schrift: TFont;
  alteSeitenzahl: Integer;
begin
  Vorschau := nil;
  Zeilen := TStringList.Create;
  Schrift := TFont.Create;
  alteSeitenzahl := gSeitenZahl;
  try
    Zeilen.Add('Synthetische Familienblattzeile');
    Vorschau := TDruckvorschauForm.Create(nil);
    Vorschau.lblSchriftart.Visible := False;
    Vorschau.btnA.Visible := False;
    Vorschau.btnA3.Visible := False;
    Vorschau.sbtWert3.Visible := False;
    Vorschau.sbtWert6.Visible := True;
    Vorschau.lblSchriftart.Enabled := False;
    Vorschau.btnA.Enabled := False;
    Vorschau.btnA3.Enabled := False;
    Vorschau.sbtWert3.Enabled := False;
    Vorschau.sbtWert6.Enabled := True;
    Vorschau.sbtWert1.Visible := False;
    Vorschau.sbtWert1.Enabled := False;

    Vorschau.BereiteFamilienblattVorschauVor('', '', Zeilen, Schrift, nil);
    Check(Vorschau.lblSchriftart.Visible);
    Check(Vorschau.btnA.Visible);
    Check(Vorschau.btnA3.Visible);
    Check(Vorschau.sbtWert3.Visible);
    Check(not Vorschau.sbtWert6.Visible);
    Check(not Vorschau.lblSchriftart.Enabled);
    Check(not Vorschau.btnA.Enabled);
    Check(not Vorschau.btnA3.Enabled);
    Check(not Vorschau.sbtWert3.Enabled);
    Check(Vorschau.sbtWert6.Enabled);
    Check(not Vorschau.sbtWert1.Visible);
    Check(not Vorschau.sbtWert1.Enabled);

    Vorschau.btnA3.Visible := False;
    Vorschau.sbtWert6.Visible := True;
    Vorschau.BereiteFamilienblattVorschauVor('', '', Zeilen, Schrift, nil);
    Check(Vorschau.btnA3.Visible);
    Check(not Vorschau.sbtWert6.Visible);
    Check(not Vorschau.btnA3.Enabled);
    Check(Vorschau.sbtWert6.Enabled);
  finally
    Vorschau.Free;
    Schrift.Free;
    Zeilen.Free;
    gSeitenZahl := alteSeitenzahl;
  end;
end;

procedure TListenvorschauTests.TestVorfahrenlistenVorschauwerkzeuge;
var
  Vorschau: TDruckvorschauForm;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    Vorschau.btnA3.Visible := False;
    Vorschau.btnA.Visible := False;
    Vorschau.btnWert2.Visible := False;
    Vorschau.btnWert1.Visible := True;
    Vorschau.btnA3.Enabled := False;
    Vorschau.btnA.Enabled := False;
    Vorschau.btnWert2.Enabled := False;
    Vorschau.btnWert1.Enabled := False;
    Vorschau.lblSchriftart.Visible := False;
    Vorschau.sbtWert3.Visible := False;
    Vorschau.sbtWert6.Visible := True;
    Vorschau.lblWert2.Caption := 'Vorher';

    Vorschau.BereiteVorfahrenlistenVorschauVor;
    Check(Vorschau.btnA3.Visible and Vorschau.btnA.Visible);
    Check(Vorschau.btnWert2.Visible and not Vorschau.btnWert1.Visible);
    Check(not Vorschau.btnA3.Enabled and not Vorschau.btnA.Enabled);
    Check(not Vorschau.btnWert2.Enabled and not Vorschau.btnWert1.Enabled);
    Check(not Vorschau.lblSchriftart.Visible);
    Check(not Vorschau.sbtWert3.Visible and Vorschau.sbtWert6.Visible);
    CheckEquals('Vorher', Vorschau.lblWert2.Caption);

    Vorschau.btnA3.Visible := False;
    Vorschau.btnWert2.Visible := False;
    Vorschau.btnWert1.Visible := True;
    Vorschau.BereiteVorfahrenlistenVorschauVor;
    Check(Vorschau.btnA3.Visible and Vorschau.btnA.Visible);
    Check(Vorschau.btnWert2.Visible and not Vorschau.btnWert1.Visible);
    Check(not Vorschau.btnWert2.Enabled and not Vorschau.btnWert1.Enabled);
    Check(not Vorschau.lblSchriftart.Visible);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestVorfahrenlisteVorschauMitTitelUndMehrerenSeiten;
var
  Vorschau: TDruckvorschauForm;
  Zeilen: TStringList;
  i: Integer;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  Zeilen := TStringList.Create;
  try
    for i := 1 to 100 do
      Zeilen.Add('Person ' + IntToStr(i) + ' * 01.01.1800 Beispielort');

    Vorschau.BereiteListenVorschauVor('Vorfahren von',
      Zeilen, 'Beispielperson (1800-1870)', 1, False, 'Vorfahren',
      'Beispielperson');
    Zeilen[0] := 'geaenderte Quelle';

    Check(Vorschau.FamilienblattVorschauAktiv);
    Check(Vorschau.FamilienblattSeitenzahl > 1);
    CheckEquals('Vorfahren von', Vorschau.ListenTitel);
    CheckEquals('Beispielperson (1800-1870)', Vorschau.ListenUntertitel);
    CheckEquals('Beispielperson', Vorschau.ListenVorschauKopfzeile);
    CheckEquals(1, Vorschau.ListenSpalten);
    CheckEquals(100, Vorschau.ListenZeilen.Count);
    CheckEquals('Person 1 * 01.01.1800 Beispielort',
      Vorschau.ListenZeilen[0]);
  finally
    Zeilen.Free;
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestTinyTafelVorschauAusgabezeilen;
var
  Vorschau: TDruckvorschauForm;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 120);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['A Erste Zeile']);
  FDaten.AppendRecord(['B Zweite Zeile']);
  FDaten.Last;
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    BereiteTinyTafelVorschauVor(Vorschau, FDaten, 'Tiny-Tafel', 'Auswahl');
    Check(Vorschau.ListenVorschauAktiv);
    CheckEquals('Tiny-Tafel', Vorschau.ListenTitel);
    CheckEquals('Auswahl', Vorschau.ListenUntertitel);
    CheckEquals('Tiny-Tafel', Vorschau.ListenKopf);
    CheckEquals(1, Vorschau.ListenSpalten);
    CheckEquals(2, Vorschau.ListenZeilen.Count);
    CheckEquals('A Erste Zeile', Vorschau.ListenZeilen[0]);
    CheckEquals('B Zweite Zeile', Vorschau.ListenZeilen[1]);
    CheckEquals('B Zweite Zeile', FDaten.FieldByName('zeile').AsString);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.TestTinyTafelVorschauwerkzeuge;
var
  Vorschau: TDruckvorschauForm;
begin
  Vorschau := TDruckvorschauForm.Create(nil);
  try
    Vorschau.btnA.Visible := True;
    Vorschau.sbtWert1.Visible := True;
    Vorschau.lblSchriftart.Visible := True;
    Vorschau.btnA.Enabled := False;
    Vorschau.sbtWert1.Enabled := False;
    Vorschau.lblSchriftart.Enabled := False;
    Vorschau.btnA3.Visible := False;
    Vorschau.sbtWert3.Visible := True;
    Vorschau.lblWert2.Caption := 'Vorher';

    Vorschau.VerbergeTinyTafelVorschauwerkzeuge;
    Check(not Vorschau.btnA.Visible);
    Check(not Vorschau.sbtWert1.Visible);
    Check(not Vorschau.lblSchriftart.Visible);
    Check(not Vorschau.btnA.Enabled and not Vorschau.sbtWert1.Enabled);
    Check(not Vorschau.lblSchriftart.Enabled);
    Check(not Vorschau.btnA3.Visible and Vorschau.sbtWert3.Visible);
    CheckEquals('Vorher', Vorschau.lblWert2.Caption);

    Vorschau.ZeigeTinyTafelVorschauwerkzeuge;
    Check(Vorschau.btnA.Visible and Vorschau.lblSchriftart.Visible);
    Check(not Vorschau.sbtWert1.Visible);
    Check(not Vorschau.btnA.Enabled and not Vorschau.sbtWert1.Enabled);
    Check(not Vorschau.lblSchriftart.Enabled);
    Check(not Vorschau.btnA3.Visible and Vorschau.sbtWert3.Visible);

    Vorschau.sbtWert1.Visible := True;
    Vorschau.VerbergeTinyTafelVorschauwerkzeuge;
    Vorschau.ZeigeTinyTafelVorschauwerkzeuge;
    Check(Vorschau.btnA.Visible and Vorschau.lblSchriftart.Visible);
    Check(not Vorschau.sbtWert1.Visible);
    CheckEquals('Vorher', Vorschau.lblWert2.Caption);
  finally
    Vorschau.Free;
  end;
end;

procedure TListenvorschauTests.FehlerBeiZweiterZeile(Sender: TDataSet);
begin
  if Sender.RecNo = 2 then
    raise Exception.Create('Lesefehler');
end;

procedure TListenvorschauTests.BeobachteTextausgabe(Sender: TObject);
begin
  Inc(FAusgabeAenderungen);
  if not FDaten.EOF then
    FAusgabeVorEnde := True;
end;

procedure TListenvorschauTests.FehlerBeiZweiterTextausgabe(Sender: TObject);
begin
  Inc(FAusgabeAenderungen);
  if FAusgabeAenderungen = 2 then
    raise Exception.Create('Ausgabefehler');
end;

procedure TListenvorschauTests.TestFamilienblattTextzeilen;
var
  Parameter: TForm17;
  Bericht: TStringList;
  Feld: TField;
begin
  FDaten.FieldDefs.Add('zeile', ftMemo);
  FDaten.CreateDataSet;
  Feld := FDaten.FieldByName('zeile');
  Parameter := TForm17.Create(nil);
  try
    Bericht := TStringList.Create;
    try
      Bericht.Add('Vorhanden');
      Parameter.UebertrageFamilienblattTextzeilen(FDaten, Feld, Bericht);
      Check(FDaten.EOF);
      CheckEquals(1, Bericht.Count);

      FDaten.Append;
      Feld.AsString := '  Alpha  ';
      FDaten.Post;
      FDaten.Append;
      Feld.Clear;
      FDaten.Post;
      FDaten.Append;
      Feld.AsString := 'Eins' + #13#10 + 'Zwei';
      FDaten.Post;
      FDaten.Last;
      Parameter.UebertrageFamilienblattTextzeilen(FDaten, Feld, Bericht);
      Check(FDaten.EOF);
      CheckEquals(4, Bericht.Count);
      CheckEquals('Vorhanden', Bericht[0]);
      CheckEquals('  Alpha  ', Bericht[1]);
      CheckEquals('', Bericht[2]);
      CheckEquals('Eins' + #13#10 + 'Zwei', Bericht[3]);
    finally
      Bericht.Free;
    end;
  finally
    Parameter.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattTextzeilenLesefehler;
var
  Parameter: TForm17;
  Bericht: TStringList;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 40);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['Erste']);
  FDaten.AppendRecord(['Zweite']);
  FDaten.First;
  Parameter := TForm17.Create(nil);
  try
    Bericht := TStringList.Create;
    try
      Bericht.Add('Vorhanden');
      FDaten.AfterScroll := FehlerBeiZweiterZeile;
      try
        Parameter.UebertrageFamilienblattTextzeilen(FDaten,
          FDaten.FieldByName('zeile'), Bericht);
        Fail('Der Lesefehler muss weitergegeben werden');
      except
        on E: Exception do
          CheckEquals('Lesefehler', E.Message);
      end;
      CheckEquals(2, FDaten.RecNo);
      CheckEquals(2, Bericht.Count);
      CheckEquals('Vorhanden', Bericht[0]);
      CheckEquals('Erste', Bericht[1]);
    finally
      FDaten.AfterScroll := nil;
      Bericht.Free;
    end;
  finally
    Parameter.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattAusgabeNachEinlesen;
var
  Parameter: TForm17;
  Bericht: TStringList;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 40);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['Erste']);
  FDaten.AppendRecord(['Zweite']);
  FAusgabeVorEnde := False;
  FAusgabeAenderungen := 0;
  Parameter := TForm17.Create(nil);
  try
    Bericht := TStringList.Create;
    try
      Bericht.OnChange := BeobachteTextausgabe;
      Parameter.UebertrageFamilienblattTextzeilen(FDaten,
        FDaten.FieldByName('zeile'), Bericht);
      Check(not FAusgabeVorEnde, 'Ausgabe erst nach dem Einlesen');
      CheckEquals(2, FAusgabeAenderungen);
      CheckEquals('Erste', Bericht[0]);
      CheckEquals('Zweite', Bericht[1]);
    finally
      Bericht.OnChange := nil;
      Bericht.Free;
    end;
  finally
    Parameter.Free;
  end;
end;

procedure TListenvorschauTests.TestFamilienblattTextzeilenAusgabefehler;
var
  Parameter: TForm17;
  Bericht: TStringList;
begin
  FDaten.FieldDefs.Add('zeile', ftString, 40);
  FDaten.CreateDataSet;
  FDaten.AppendRecord(['Erste']);
  FDaten.AppendRecord(['Zweite']);
  FDaten.AppendRecord(['Dritte']);
  FAusgabeAenderungen := 0;
  Parameter := TForm17.Create(nil);
  try
    Bericht := TStringList.Create;
    try
      Bericht.Add('Vorhanden');
      Bericht.OnChange := FehlerBeiZweiterTextausgabe;
      try
        Parameter.UebertrageFamilienblattTextzeilen(FDaten,
          FDaten.FieldByName('zeile'), Bericht);
        Fail('Der Ausgabefehler muss weitergegeben werden');
      except
        on E: Exception do
          CheckEquals('Ausgabefehler', E.Message);
      end;
      CheckEquals(2, FAusgabeAenderungen);
      CheckEquals(3, Bericht.Count);
      CheckEquals('Vorhanden', Bericht[0]);
      CheckEquals('Erste', Bericht[1]);
      CheckEquals('Zweite', Bericht[2]);
      Check(FDaten.EOF, 'Die Quelle wurde vor der Ausgabe vollstaendig gelesen');
    finally
      Bericht.OnChange := nil;
      Bericht.Free;
    end;
  finally
    Parameter.Free;
  end;
end;

initialization
  RegisterTest(TListenvorschauTests.Suite);
end.
