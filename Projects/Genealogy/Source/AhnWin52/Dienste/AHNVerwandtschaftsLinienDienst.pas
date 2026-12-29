unit AHNVerwandtschaftsLinienDienst;

interface

uses Graphics, AHNVerwandtschaftsLayout;

procedure ZeichneNachfahrenVerbindungen(ACanvas: TCanvas;
  const ARaster: TChartRows; AAnzahl, ABoxBreite, ABoxHoehe,
  AAbstandX, AAbstandY: Integer; ASkala: Extended; Vertikal: Boolean);
procedure ZeichneVorfahrenVerbindungen(ACanvas: TCanvas;
  const ARaster: TChartRows; const APersonen: TChartPersons; AGenerationen, ABoxBreite, ABoxHoehe,
  AEinzug, AAbstandX, AAbstandY: Integer; ASkala: Extended;
  AVertikal, AVorschau: Boolean);

implementation

uses AHNVerwandtschaftsLinien;

type
  TCanvasLinien = class
  private
    FCanvas: TCanvas;
    FSkala: Extended;
  public
    procedure Zeichne(X1, Y1, X2, Y2: Integer);
  end;

procedure TCanvasLinien.Zeichne(X1, Y1, X2, Y2: Integer);
begin
  FCanvas.MoveTo(Round(X1 * FSkala), Round(Y1 * FSkala));
  FCanvas.LineTo(Round(X2 * FSkala), Round(Y2 * FSkala));
end;

procedure ZeichneVorfahrenVerbindungen(ACanvas: TCanvas;
  const ARaster: TChartRows; const APersonen: TChartPersons; AGenerationen, ABoxBreite, ABoxHoehe,
  AEinzug, AAbstandX, AAbstandY: Integer; ASkala: Extended;
  AVertikal, AVorschau: Boolean);
var
  Linien: TCanvasLinien;
begin
  Linien := TCanvasLinien.Create;
  try
    Linien.FCanvas := ACanvas;
    Linien.FSkala := 1;
    ErzeugeVorfahrenLinien(ARaster, APersonen, AGenerationen, ABoxBreite, ABoxHoehe,
      AEinzug, AAbstandX, AAbstandY, ASkala, AVertikal, AVorschau,
      @Linien.Zeichne);
  finally
    Linien.Free;
  end;
end;

procedure ZeichneNachfahrenVerbindungen(ACanvas: TCanvas;
  const ARaster: TChartRows; AAnzahl, ABoxBreite, ABoxHoehe,
  AAbstandX, AAbstandY: Integer; ASkala: Extended; Vertikal: Boolean);
var
  Linien: TCanvasLinien;
begin
  Linien := TCanvasLinien.Create;
  try
    Linien.FCanvas := ACanvas;
    Linien.FSkala := ASkala;
    ACanvas.Pen.Color := clBlack;
    ErzeugeNachfahrenLinien(ARaster, AAnzahl, ABoxBreite, ABoxHoehe,
      AAbstandX, AAbstandY, Vertikal, @Linien.Zeichne);
  finally
    Linien.Free;
  end;
end;

end.
