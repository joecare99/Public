unit AHNGrafikTextumbruchDienst;

interface

uses Classes, Graphics;

procedure BereiteGrafiktextVor(AZeilen: TStrings; ACanvas: TCanvas;
  const ASchrift: AnsiString; ABreite: Integer; ASkala: Extended;
  var ASlots: array of AnsiString; out AAnzahl: Integer;
  var AMaxAnzahl: Integer);

implementation

uses AHNGrafikTextumbruch, AHNVerwandtschaftsFormat;

type
  TCanvasTextbreite = class
  private
    FCanvas: TCanvas;
  public
    constructor Create(ACanvas: TCanvas);
    function Messen(const AText: AnsiString; AFett: Boolean): Integer;
  end;

constructor TCanvasTextbreite.Create(ACanvas: TCanvas);
begin
  inherited Create;
  FCanvas := ACanvas;
end;

function TCanvasTextbreite.Messen(const AText: AnsiString;
  AFett: Boolean): Integer;
begin
  if AFett then FCanvas.Font.Style := [fsBold]
  else FCanvas.Font.Style := [];
  Result := FCanvas.TextWidth(GrafikSichtbarerName(AText));
end;

procedure BereiteGrafiktextVor(AZeilen: TStrings; ACanvas: TCanvas;
  const ASchrift: AnsiString; ABreite: Integer; ASkala: Extended;
  var ASlots: array of AnsiString; out AAnzahl: Integer;
  var AMaxAnzahl: Integer);
var
  Messung: TCanvasTextbreite;
  Zeilen: TStringList;
  I: Integer;
begin
  ACanvas.Font.Name := ASchrift;
  AAnzahl := 0;
  Messung := TCanvasTextbreite.Create(ACanvas);
  try
    Zeilen := TStringList.Create;
    try
      ZerlegeGrafikzeilen(AZeilen, Zeilen, Round(ABreite * ASkala),
        @Messung.Messen);
      AAnzahl := Zeilen.Count;
      for I := 0 to AAnzahl - 1 do
        if I <= High(ASlots) then ASlots[I] := Zeilen[I];
      if AAnzahl > AMaxAnzahl then AMaxAnzahl := AAnzahl;
    finally
      Zeilen.Free;
    end;
  finally
    Messung.Free;
  end;
end;

end.
