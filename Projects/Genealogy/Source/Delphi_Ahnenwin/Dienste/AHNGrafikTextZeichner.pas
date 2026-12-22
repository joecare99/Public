unit AHNGrafikTextZeichner;

interface

uses Graphics;

procedure ZeichnePersonenname(ACanvas: TCanvas; AX, AY: Integer;
  const AText: AnsiString; ANameStyle: TFontStyles);

implementation

uses AHNVerwandtschaftsFormat;

procedure ZeichnePersonenname(ACanvas: TCanvas; AX, AY: Integer;
  const AText: AnsiString; ANameStyle: TFontStyles);
var
  NameTeil, BekenntnisTeil, VornameTeil, Suffix: AnsiString;
  TrennerName, TrennerVorname, X: Integer;
begin
  TrennerName := Pos(#1, AText);
  TrennerVorname := Pos(#2, AText);
  if (TrennerName = 0) or (TrennerVorname <= TrennerName) then
  begin
    ACanvas.TextOut(AX, AY, GrafikSichtbarerName(AText));
    Exit;
  end;
  NameTeil := Copy(AText, 1, TrennerName - 1);
  BekenntnisTeil := Copy(AText, TrennerName + 1,
    TrennerVorname - TrennerName - 1);
  VornameTeil := Copy(AText, TrennerVorname + 1, MaxInt);
  Suffix := '';
  if Pos(' (', NameTeil) > 0 then
  begin
    Suffix := Copy(NameTeil, Pos(' (', NameTeil) + 1, MaxInt);
    NameTeil := Copy(NameTeil, 1, Pos(' (', NameTeil) - 1);
  end;
  ACanvas.Font.Style := ANameStyle;
  ACanvas.TextOut(AX, AY, NameTeil);
  X := AX + ACanvas.TextWidth(NameTeil) + 2;
  ACanvas.Font.Style := [];
  ACanvas.TextOut(X, AY, Suffix + BekenntnisTeil);
  Inc(X, ACanvas.TextWidth(Suffix + BekenntnisTeil) + 2);
  ACanvas.Font.Style := ANameStyle;
  ACanvas.TextOut(X, AY, VornameTeil);
end;

end.
