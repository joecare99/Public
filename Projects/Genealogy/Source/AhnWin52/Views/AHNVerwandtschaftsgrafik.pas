unit AHNVerwandtschaftsgrafik;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls,
  Buttons,
  AHNGrafikoptionen, AHW52ConfiguredGraphicSources,
  AHNGrafikErmittlungSitzung, AHNGrafikLayoutSitzung,
  AHNGrafikZeichnenSitzung, AHNVerwandtschaftsRaster,
  AHNFaecherModell;

type
  TForm13 = class(TForm)
  private
    FOptions: TGrafikoptionen;
    FSources: TAHW52ConfiguredGraphicSources;
    FTextSource: TAHW52GraphicTextSource;
    FPersonSource: TAHW52GraphicPersonSource;
    FAncestorSource: TAHW52AncestorGraphicSource;
    FDescendantSource: TAHW52DescendantGraphicSource;
    FFanSource: TAHW52FanGraphicSource;
    FFanPersons: TFaecherPersonen;
    FMeasureBitmap: TBitmap;
    FState: TGrafikErmittlungZustand;
    FCalculated: Boolean;
    procedure BuildChart;
    procedure UpdateScrollBars(const ABounds: TGrafikScrollGrenzen);
    procedure ScrollChanged(Sender: TObject);
    procedure ZeigeGrafikvorschau;
  published
    pntGrafik: TPaintBox;
    panSteuerung: TPanel;
    scrHorizontal: TScrollBar;
    scrVertikal: TScrollBar;
    memNotizen: TMemo;
    lblStatus: TLabel;
    sbtPDF: TSpeedButton;
    procedure pntGrafikPaint(Sender: TObject);
    procedure scrHorizontalChange(Sender: TObject);
    procedure scrVertikalChange(Sender: TObject);
    procedure sbtPDFClick(Sender: TObject);
  public
    constructor CreateChart(AOwner: TComponent;
      ASources: TAHW52ConfiguredGraphicSources;
      const AOptions: TGrafikoptionen);
    destructor Destroy; override;
    function ErzeugeGrafikBitmap: TBitmap;
  end;

implementation

uses
  Math, Dialogs, Types, AHNGrafikVorbereitungModell, AHNFaecherZeichnen,
  AHW52GraphicVorschauSeiten, AHNDruckvorschau, AHW52ReportPrinter,
  FpPdfReportWriter, ReportPdfContracts;

{$R *.lfm}
{$WARN 5024 OFF}

constructor TForm13.CreateChart(AOwner: TComponent;
  ASources: TAHW52ConfiguredGraphicSources; const AOptions: TGrafikoptionen);
var
  Initial: TGrafikInitialwerte;
begin
  inherited Create(AOwner);
  if ASources = nil then
    raise EArgumentNilException.Create('ASources');
  FSources := ASources;
  FOptions := AOptions;
  lblStatus.Caption := 'Grafik wird vorbereitet...';

  FMeasureBitmap := TBitmap.Create;
  FMeasureBitmap.SetSize(1, 1);
  Initial := BerechneGrafikInitialwerte;
  FState.Layout.Modus := 'Vorgr1';
  case FOptions.Modus of
    gmVorfahrenHorizontal: FState.Layout.Modus := 'Vorgr1';
    gmVorfahrenVertikal: FState.Layout.Modus := 'Vorgr2';
    gmNachfahrenHorizontal: FState.Layout.Modus := 'Nachgr1';
    gmNachfahrenVertikal: FState.Layout.Modus := 'Nachgr2';
    gmFaecher: ;
  end;
  FState.Layout.Schrift := 'Arial';
  FState.Layout.Zusatzbreite := Initial.Zusatzbreite;
  FState.Layout.Religion := FOptions.Bekenntnis;
  FState.Layout.Beruf := FOptions.Beruf;
  FState.Layout.Hausname := FOptions.Hofname;
  FState.Layout.Zeichnen.GrafikSkala := Initial.Skala;
  FState.Layout.Zeichnen.Skala := 1;
  FState.Layout.Zeichnen.Masse.BoxBreite := Initial.Kastenbreite;
  FState.Layout.Zeichnen.Proband := FSources.CurrentPerson;
  FState.Layout.Zeichnen.Generationen := FOptions.Generationen;
  FState.Layout.Zeichnen.MitKekule := FOptions.Kekule;
  FState.Layout.Zeichnen.MitNummer := FOptions.DatensatzNr;
  FState.Layout.Zeichnen.MitID := FOptions.ID;
  FState.Layout.Zeichnen.MitBild := FOptions.Bilder;
  FState.Layout.Zentriert := FOptions.Zentriert;
  FState.Layout.LueckenHalbspalten := FOptions.Halbspalten;
  FState.Layout.Zeichnen.Halbspalten := FOptions.Zentriert or
    (FOptions.Halbspalten > 0);
  FState.WunschGenerationen := FOptions.Generationen;
  FState.Verschiebung := FOptions.KekuleStart;
  FState.Jahresfilter := 0;
  if FOptions.Modus = gmFaecher then
  begin
    Caption := 'Vorfahren-Fächerdiagramm';
    scrVertikal.Visible := False;
    scrHorizontal.Visible := False;
  end;
end;

destructor TForm13.Destroy;
begin
  FTextSource.Free;
  FPersonSource.Free;
  FAncestorSource.Free;
  FDescendantSource.Free;
  FFanSource.Free;
  FMeasureBitmap.Free;
  if FState.Layout.Zeichnen.RasterA <> nil then
    Dispose(FState.Layout.Zeichnen.RasterA);
  if FState.Layout.Zeichnen.RasterB <> nil then
    Dispose(FState.Layout.Zeichnen.RasterB);
  if FState.Layout.QuellX <> nil then Dispose(FState.Layout.QuellX);
  if FState.Layout.QuellY <> nil then Dispose(FState.Layout.QuellY);
  if FState.Layout.VorfahrenKoordinaten <> nil then
    Dispose(FState.Layout.VorfahrenKoordinaten);
  FSources.Free;
  inherited Destroy;
end;

procedure TForm13.BuildChart;
var
  IsAncestor: Boolean;
begin
  if FCalculated then Exit;
  FCalculated := True;
  if FOptions.Modus = gmFaecher then
  begin
    FFanSource := FSources.NewFanSource;
    FFanPersons := ErmittleFaecher(FFanSource, FSources.CurrentPerson,
      FOptions.Generationen);
    FState.Gefunden := (Length(FFanPersons) > 1) and
      (FFanPersons[1].Nummer = FSources.CurrentPerson);
    FState.Erfolgreich := True;
    lblStatus.Caption := Format('%d Generationen', [FOptions.Generationen]);
    Exit;
  end;
  New(FState.Layout.Zeichnen.RasterA);
  New(FState.Layout.Zeichnen.RasterB);
  FillChar(FState.Layout.Zeichnen.RasterA^,
    SizeOf(FState.Layout.Zeichnen.RasterA^), 0);
  FillChar(FState.Layout.Zeichnen.RasterB^,
    SizeOf(FState.Layout.Zeichnen.RasterB^), 0);
  New(FState.Layout.QuellX);
  New(FState.Layout.QuellY);
  FillChar(FState.Layout.QuellX^, SizeOf(FState.Layout.QuellX^), 0);
  FillChar(FState.Layout.QuellY^, SizeOf(FState.Layout.QuellY^), 0);
  New(FState.Layout.VorfahrenKoordinaten);
  FillChar(FState.Layout.VorfahrenKoordinaten^,
    SizeOf(FState.Layout.VorfahrenKoordinaten^), 0);

  FTextSource := FSources.NewTextSource;
  FPersonSource := FSources.NewPersonSource;
  IsAncestor := FOptions.Modus in [gmVorfahrenHorizontal,
    gmVorfahrenVertikal];
  if IsAncestor then
  begin
    FAncestorSource := FSources.NewAncestorSource;
    ErmittleVorfahrenInSitzung(FAncestorSource, True, FState);
  end
  else
  begin
    FDescendantSource := FSources.NewDescendantSource;
    ErmittleNachfahrenInSitzung(pntGrafik.Canvas, FDescendantSource, FState);
  end;
  if not FState.Erfolgreich then
    raise Exception.Create('Die Verwandtschaftsgrafik konnte nicht berechnet werden.');
  if not FState.Gefunden then
    lblStatus.Caption := 'Keine passenden Personen gefunden.'
  else
    lblStatus.Caption := Format('%d Generationen, %d Personen',
      [FState.Layout.Zeichnen.Generationen, FState.Layout.Zeichnen.Anzahl]);
end;

procedure TForm13.UpdateScrollBars(
  const ABounds: TGrafikScrollGrenzen);
begin
  scrVertikal.Max := Max(0, ABounds.X - pntGrafik.ClientWidth);
  scrHorizontal.Max := Max(0, ABounds.Y - pntGrafik.ClientHeight);
  scrVertikal.PageSize := pntGrafik.ClientWidth;
  scrHorizontal.PageSize := pntGrafik.ClientHeight;
  scrVertikal.SmallChange := Max(1, FState.Layout.Zeichnen.Masse.BoxBreite div 4);
  scrHorizontal.SmallChange := Max(1, FState.Layout.Zeichnen.Masse.Zeilenhoehe);
end;

procedure TForm13.ScrollChanged(Sender: TObject);
begin
  if FCalculated then pntGrafik.Invalidate;
end;

procedure TForm13.scrHorizontalChange(Sender: TObject);
begin
  ScrollChanged(Sender);
end;

procedure TForm13.scrVertikalChange(Sender: TObject);
begin
  ScrollChanged(Sender);
end;

procedure TForm13.pntGrafikPaint(Sender: TObject);
var
  IsAncestor, IsVertical: Boolean;
  Bounds: TGrafikScrollGrenzen;
begin
  try
    BuildChart;
    if FOptions.Modus = gmFaecher then
    begin
      ZeichneFaecher(pntGrafik.Canvas, pntGrafik.ClientWidth,
        pntGrafik.ClientHeight, FFanPersons, FOptions.Generationen,
        FState.Layout.Schrift);
      Exit;
    end;
    if not FState.Gefunden then Exit;
    IsAncestor := FOptions.Modus in [gmVorfahrenHorizontal,
      gmVorfahrenVertikal];
    IsVertical := FOptions.Modus in [gmVorfahrenVertikal,
      gmNachfahrenVertikal];
    BereiteGrafikSitzungVor(pntGrafik.Canvas, pntGrafik.Canvas,
      FMeasureBitmap.Canvas, FTextSource, IsAncestor, IsVertical, True,
      scrVertikal.Position, scrHorizontal.Position, FState.Layout);
    ZeichneGrafikSitzung(pntGrafik.Canvas, FPersonSource, IsAncestor,
      IsVertical, True, FState.Layout.Zeichnen, Bounds);
    UpdateScrollBars(Bounds);
  except
    on E: Exception do
    begin
      lblStatus.Caption := 'Grafikfehler: ' + E.Message;
      pntGrafik.Canvas.Brush.Color := clWhite;
      pntGrafik.Canvas.FillRect(pntGrafik.ClientRect);
    end;
  end;
end;

function TForm13.ErzeugeGrafikBitmap: TBitmap;
var
  IsAncestor, IsVertical: Boolean;
  Bounds: TGrafikScrollGrenzen;
  Bitmap: TBitmap;
  W, H: Integer;
begin
  Result := nil;
  BuildChart;
  if FOptions.Modus = gmFaecher then
  begin
    Bitmap := TBitmap.Create;
    try
      Bitmap.PixelFormat := pf24bit;
      Bitmap.SetSize(FaecherExportBreite, FaecherExportHoehe);
      ZeichneFaecher(Bitmap.Canvas, Bitmap.Width, Bitmap.Height, FFanPersons,
        FOptions.Generationen, FState.Layout.Schrift);
    except
      Bitmap.Free;
      raise;
    end;
    Exit(Bitmap);
  end;
  if not FState.Gefunden then Exit;
  IsAncestor := FOptions.Modus in [gmVorfahrenHorizontal,
    gmVorfahrenVertikal];
  IsVertical := FOptions.Modus in [gmVorfahrenVertikal,
    gmNachfahrenVertikal];
  BereiteGrafikSitzungVor(FMeasureBitmap.Canvas, FMeasureBitmap.Canvas,
    FMeasureBitmap.Canvas, FTextSource, IsAncestor, IsVertical, False, 0, 0,
    FState.Layout);
  ZeichneGrafikSitzung(FMeasureBitmap.Canvas, FPersonSource, IsAncestor,
    IsVertical, False, FState.Layout.Zeichnen, Bounds);
  W := Max(1, Bounds.X);
  H := Max(1, Bounds.Y);
  Bitmap := TBitmap.Create;
  try
    Bitmap.PixelFormat := pf24bit;
    Bitmap.SetSize(W, H);
    Bitmap.Canvas.Brush.Color := clWhite;
    Bitmap.Canvas.FillRect(Rect(0, 0, W, H));
    BereiteGrafikSitzungVor(Bitmap.Canvas, Bitmap.Canvas,
      FMeasureBitmap.Canvas, FTextSource, IsAncestor, IsVertical, False, 0, 0,
      FState.Layout);
    ZeichneGrafikSitzung(Bitmap.Canvas, FPersonSource, IsAncestor,
      IsVertical, False, FState.Layout.Zeichnen, Bounds);
  except
    Bitmap.Free;
    raise;
  end;
  Result := Bitmap;
end;

procedure TForm13.ZeigeGrafikvorschau;
var
  Bitmap: TBitmap;
  Seiten: IReportPageSource;
  Vorschau: TDruckvorschauForm;
begin
  Bitmap := ErzeugeGrafikBitmap;
  try
    if Bitmap = nil then
      raise Exception.Create('Die Grafik konnte nicht erzeugt werden.');
    Seiten := CreateAHW52GraphicVorschauSeiten(Bitmap, Bitmap.Width,
      Bitmap.Height);
  finally
    Bitmap.Free;
  end;
  Vorschau := TDruckvorschauForm.CreatePreview(Self, Caption, Seiten,
    TFpPdfReportWriter.Create, CreateAHW52ReportPrinter);
  try
    Vorschau.ShowModal;
  finally
    Vorschau.Free;
  end;
end;

procedure TForm13.sbtPDFClick(Sender: TObject);
begin
  ZeigeGrafikvorschau;
end;

end.
