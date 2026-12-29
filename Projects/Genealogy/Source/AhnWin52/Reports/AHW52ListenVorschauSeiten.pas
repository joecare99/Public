unit AHW52ListenVorschauSeiten;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, ReportPdfContracts;

{ Erzeugt paginierte Vorschauseiten für einfache Textlisten (z. B. die
  Mehrfach-Einträge). Die Referenz nutzt dafür QuickReport; der Port bildet
  denselben Zeileninhalt als Seitenquelle für TDruckvorschauForm ab. }
function CreateAHW52ListenVorschauSeiten(const ATitel, AUntertitel: string;
  ALines: TStrings): IReportPageSource;

implementation

uses SysUtils, Math, Graphics, Types;

const
  ZeilenProSeite = 45;

type
  TAHW52ListenVorschauSeiten = class(TInterfacedObject, IReportPageSource)
  private
    FTitle, FSubtitle: string;
    FLines: TStringList;
    function SeitenAnzahl: Integer;
  public
    constructor Create(const ATitel, AUntertitel: string; ALines: TStrings);
    destructor Destroy; override;
    function GetPageCount: Integer;
    function GetPageDefinition(AIndex: Integer): TReportPageDefinition;
    procedure RenderPage(AIndex: Integer; ACanvas: TCanvas;
      const ATargetBounds: TRect);
  end;

constructor TAHW52ListenVorschauSeiten.Create(const ATitel, AUntertitel: string;
  ALines: TStrings);
begin
  inherited Create;
  FTitle := ATitel;
  FSubtitle := AUntertitel;
  FLines := TStringList.Create;
  if ALines <> nil then
    FLines.Assign(ALines);
end;

destructor TAHW52ListenVorschauSeiten.Destroy;
begin
  FLines.Free;
  inherited Destroy;
end;

function TAHW52ListenVorschauSeiten.SeitenAnzahl: Integer;
begin
  if FLines.Count <= 0 then
    Result := 1
  else
    Result := (FLines.Count + ZeilenProSeite - 1) div ZeilenProSeite;
end;

function TAHW52ListenVorschauSeiten.GetPageCount: Integer;
begin
  Result := SeitenAnzahl;
end;

function TAHW52ListenVorschauSeiten.GetPageDefinition(
  AIndex: Integer): TReportPageDefinition;
begin
  if (AIndex < 0) or (AIndex >= GetPageCount) then
    raise ERangeError.Create('Ungültige Vorschauseite.');
  Result.WidthPoints := 595;
  Result.HeightPoints := 842;
  Result.Orientation := rpoPortrait;
end;

procedure TAHW52ListenVorschauSeiten.RenderPage(AIndex: Integer;
  ACanvas: TCanvas; const ATargetBounds: TRect);
var
  W, H, X, Y, Zeilenhoehe, ErsteZeile, LetzteZeile, I: Integer;
begin
  GetPageDefinition(AIndex);
  if ACanvas = nil then raise EArgumentNilException.Create('ACanvas');
  W := ATargetBounds.Right - ATargetBounds.Left;
  H := ATargetBounds.Bottom - ATargetBounds.Top;
  if (W <= 0) or (H <= 0) then
    raise EArgumentException.Create('Ungültiger Seitenbereich.');

  ACanvas.Brush.Color := clWhite;
  ACanvas.FillRect(ATargetBounds);
  ACanvas.Font.Name := 'Arial';
  ACanvas.Font.Color := clBlack;
  ACanvas.Font.Style := [fsBold];
  ACanvas.Font.Size := Max(8, H div 55);
  X := ATargetBounds.Left + W div 12;
  Y := ATargetBounds.Top + H div 18;
  ACanvas.TextOut(X, Y, FTitle);

  ACanvas.Font.Style := [];
  ACanvas.Font.Size := Max(7, H div 80);
  if FSubtitle <> '' then
  begin
    Inc(Y, H div 22);
    ACanvas.TextOut(X, Y, FSubtitle);
  end;

  Inc(Y, H div 18);
  Zeilenhoehe := Max(1, H div 60);
  ErsteZeile := AIndex * ZeilenProSeite;
  LetzteZeile := Min(FLines.Count, ErsteZeile + ZeilenProSeite) - 1;
  for I := ErsteZeile to LetzteZeile do
  begin
    ACanvas.TextOut(X, Y, FLines[I]);
    Inc(Y, Zeilenhoehe);
  end;

  ACanvas.Font.Size := Max(7, H div 90);
  ACanvas.TextOut(ATargetBounds.Left + W div 2,
    ATargetBounds.Bottom - H div 20,
    Format('Seite %d von %d', [AIndex + 1, GetPageCount]));
end;

function CreateAHW52ListenVorschauSeiten(const ATitel, AUntertitel: string;
  ALines: TStrings): IReportPageSource;
begin
  Result := TAHW52ListenVorschauSeiten.Create(ATitel, AUntertitel, ALines);
end;

end.
