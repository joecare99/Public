unit AHW52Verwandtschaftsgrafik;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls,
  AHW52Grafikoptionen, AHW52ConfiguredGraphicSources,
  AHNGrafikErmittlungSitzung, AHNGrafikLayoutSitzung,
  AHNGrafikZeichnenSitzung, AHNVerwandtschaftsRaster,
  AHNFaecherModell;

type
  TAHW52VerwandtschaftsgrafikForm = class(TForm)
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
    FCanvasBox: TPaintBox;
    FScrollX, FScrollY: TScrollBar;
    FStatus: TLabel;
    FState: TGrafikErmittlungZustand;
    FCalculated: Boolean;
    procedure BuildChart;
    procedure UpdateScrollBars(const ABounds: TGrafikScrollGrenzen);
    procedure ScrollChanged(Sender: TObject);
    procedure PaintChart(Sender: TObject);
  public
    constructor CreateChart(AOwner: TComponent;
      ASources: TAHW52ConfiguredGraphicSources;
      const AOptions: TGrafikoptionen);
    destructor Destroy; override;
  end;

implementation

uses
  Math, AHNGrafikVorbereitungModell, AHNFaecherZeichnen;

constructor TAHW52VerwandtschaftsgrafikForm.CreateChart(AOwner: TComponent;
  ASources: TAHW52ConfiguredGraphicSources; const AOptions: TGrafikoptionen);
var
  TopPanel: TPanel;
  CloseButton: TButton;
  Initial: TGrafikInitialwerte;
begin
  inherited CreateNew(AOwner, 1);
  if ASources = nil then
    raise EArgumentNilException.Create('ASources');
  FSources := ASources;
  FOptions := AOptions;
  Caption := 'Verwandtschaftsgrafik';
  Position := poScreenCenter;
  Width := 920;
  Height := 680;

  TopPanel := TPanel.Create(Self);
  TopPanel.Parent := Self;
  TopPanel.Align := alTop;
  TopPanel.Height := 34;
  TopPanel.BevelOuter := bvNone;

  FStatus := TLabel.Create(Self);
  FStatus.Parent := TopPanel;
  FStatus.Align := alClient;
  FStatus.Layout := tlCenter;
  FStatus.Caption := 'Grafik wird vorbereitet...';

  CloseButton := TButton.Create(Self);
  CloseButton.Parent := TopPanel;
  CloseButton.Align := alRight;
  CloseButton.Caption := 'Schließen';
  CloseButton.ModalResult := mrClose;
  CloseButton.Width := 90;

  FScrollY := TScrollBar.Create(Self);
  FScrollY.Parent := Self;
  FScrollY.Align := alRight;
  FScrollY.Kind := sbVertical;
  FScrollY.OnChange := @ScrollChanged;

  FScrollX := TScrollBar.Create(Self);
  FScrollX.Parent := Self;
  FScrollX.Align := alBottom;
  FScrollX.Kind := sbHorizontal;
  FScrollX.OnChange := @ScrollChanged;

  FCanvasBox := TPaintBox.Create(Self);
  FCanvasBox.Parent := Self;
  FCanvasBox.Align := alClient;
  FCanvasBox.OnPaint := @PaintChart;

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
  FState.WunschGenerationen := FOptions.Generationen;
  FState.Verschiebung := FOptions.KekuleStart;
  FState.Jahresfilter := 0;
  if FOptions.Modus = gmFaecher then
  begin
    Caption := 'Vorfahren-Fächerdiagramm';
    FScrollX.Visible := False;
    FScrollY.Visible := False;
  end;
end;

destructor TAHW52VerwandtschaftsgrafikForm.Destroy;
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
  inherited Destroy;
end;

procedure TAHW52VerwandtschaftsgrafikForm.BuildChart;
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
    FStatus.Caption := Format('%d Generationen', [FOptions.Generationen]);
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
    ErmittleNachfahrenInSitzung(FCanvasBox.Canvas, FDescendantSource, FState);
  end;
  if not FState.Erfolgreich then
    raise Exception.Create('Die Verwandtschaftsgrafik konnte nicht berechnet werden.');
  if not FState.Gefunden then
    FStatus.Caption := 'Keine passenden Personen gefunden.'
  else
    FStatus.Caption := Format('%d Generationen, %d Personen',
      [FState.Layout.Zeichnen.Generationen, FState.Layout.Zeichnen.Anzahl]);
end;

procedure TAHW52VerwandtschaftsgrafikForm.UpdateScrollBars(
  const ABounds: TGrafikScrollGrenzen);
begin
  FScrollX.Max := Max(0, ABounds.X - FCanvasBox.ClientWidth);
  FScrollY.Max := Max(0, ABounds.Y - FCanvasBox.ClientHeight);
  FScrollX.PageSize := FCanvasBox.ClientWidth;
  FScrollY.PageSize := FCanvasBox.ClientHeight;
  FScrollX.SmallChange := Max(1, FState.Layout.Zeichnen.Masse.BoxBreite div 4);
  FScrollY.SmallChange := Max(1, FState.Layout.Zeichnen.Masse.Zeilenhoehe);
end;

procedure TAHW52VerwandtschaftsgrafikForm.ScrollChanged(Sender: TObject);
begin
  if FCalculated then FCanvasBox.Invalidate;
end;

procedure TAHW52VerwandtschaftsgrafikForm.PaintChart(Sender: TObject);
var
  IsAncestor, IsVertical: Boolean;
  Bounds: TGrafikScrollGrenzen;
begin
  try
    BuildChart;
    if FOptions.Modus = gmFaecher then
    begin
      ZeichneFaecher(FCanvasBox.Canvas, FCanvasBox.ClientWidth,
        FCanvasBox.ClientHeight, FFanPersons, FOptions.Generationen,
        FState.Layout.Schrift);
      Exit;
    end;
    if not FState.Gefunden then Exit;
    IsAncestor := FOptions.Modus in [gmVorfahrenHorizontal,
      gmVorfahrenVertikal];
    IsVertical := FOptions.Modus in [gmVorfahrenVertikal,
      gmNachfahrenVertikal];
    BereiteGrafikSitzungVor(FCanvasBox.Canvas, FCanvasBox.Canvas,
      FMeasureBitmap.Canvas, FTextSource, IsAncestor, IsVertical, True,
      FScrollX.Position, FScrollY.Position, FState.Layout);
    ZeichneGrafikSitzung(FCanvasBox.Canvas, FPersonSource, IsAncestor,
      IsVertical, True, FState.Layout.Zeichnen, Bounds);
    UpdateScrollBars(Bounds);
  except
    on E: Exception do
    begin
      FStatus.Caption := 'Grafikfehler: ' + E.Message;
      FCanvasBox.Canvas.Brush.Color := clWhite;
      FCanvasBox.Canvas.FillRect(FCanvasBox.ClientRect);
    end;
  end;
end;

end.
