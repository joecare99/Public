unit AHNBilderGalerie;

{-------------------------------------------------------------------------------
  W3 frame pilot: gallery view for the Pictures tab (TabSheet9).

  The frame owns only gallery controls and their local selection display.
  The host supplies the current data path/person and keeps responsibility for
  reading the BDE record and for the main-person Image1. Legacy slot mapping
  and the historical Image26 visibility/cleanup behavior are preserved.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Forms, Controls, JPEG, AHNHelpers;

type
  TBilderGalerieFrame = class(TFrame)
  private
    function BildSlot(ANummer: Integer): TImage;
  published
    Image2: TImage;
    Image3: TImage;
    Image4: TImage;
    Image5: TImage;
    Image6: TImage;
    Image7: TImage;
    Image8: TImage;
    Image9: TImage;
    Image10: TImage;
    Image11: TImage;
    Image12: TImage;
    Image13: TImage;
    Image14: TImage;
    Image15: TImage;
    Image16: TImage;
    Image17: TImage;
    Image18: TImage;
    Image19: TImage;
    Image20: TImage;
    Image21: TImage;
    Image22: TImage;
    Image23: TImage;
    Image24: TImage;
    Image25: TImage;
    Image26: TImage;
    Label94: TLabel;
    Label95: TLabel;
    Label96: TLabel;
    Label97: TLabel;
    Label98: TLabel;
    Label72: TLabel;
    procedure BildAngeklickt(Sender: TObject);
  public
    procedure ZeigeBilder(const ADatenPfad: string; ANummer: Integer;
      const ANachname, AVorname: AnsiString);
    procedure BeimVerlassen;
  end;

implementation

{$R ..\Forms\BilderGalerie.dfm}

function TBilderGalerieFrame.BildSlot(ANummer: Integer): TImage;
begin
  case ANummer of
    2: Result := Image2;
    3: Result := Image3;
    4: Result := Image4;
    5: Result := Image5;
    6: Result := Image6;
    7: Result := Image7;
    8: Result := Image8;
    9: Result := Image9;
    10: Result := Image10;
    11: Result := Image11;
    12: Result := Image12;
    13: Result := Image13;
    14: Result := Image14;
    15: Result := Image15;
    16: Result := Image16;
    17: Result := Image17;
    18: Result := Image18;
    19: Result := Image19;
    20: Result := Image20;
    21: Result := Image21;
    22: Result := Image22;
    23: Result := Image23;
    24: Result := Image24;
    25: Result := Image25;
    26: Result := Image26;
  else
    Result := nil;
  end;
end;

procedure TBilderGalerieFrame.ZeigeBilder(const ADatenPfad: string;
  ANummer: Integer; const ANachname, AVorname: AnsiString);
var
  pfad, nummer, datei: string;
  zeichen: Char;
  slot: Integer;
  bild: TImage;
begin
  { The original clears the two visible selection markers on entry, hides
    images 2..25 (Image22 twice), and leaves Image26 untouched. Preserve this
    oddity as part of the W3 behavior baseline. }
  Label98.Caption := '';
  Label94.Caption := '';
  pfad := IncludeTrailingPathDelimiter(ADatenPfad) + 'Bilder\';
  Image2.Visible := False;
  Image3.Visible := False;
  Image4.Visible := False;
  Image5.Visible := False;
  Image6.Visible := False;
  Image7.Visible := False;
  Image8.Visible := False;
  Image9.Visible := False;
  Image10.Visible := False;
  Image11.Visible := False;
  Image12.Visible := False;
  Image13.Visible := False;
  Image14.Visible := False;
  Image15.Visible := False;
  Image16.Visible := False;
  Image17.Visible := False;
  Image18.Visible := False;
  Image19.Visible := False;
  Image20.Visible := False;
  Image21.Visible := False;
  Image22.Visible := False;
  Image22.Visible := False;
  Image23.Visible := False;
  Image24.Visible := False;
  Image25.Visible := False;

  Label72.Caption := string(UmlautObercase(ANachname)) + ' ' + string(AVorname);
  nummer := IntToStr(ANummer);
  zeichen := #61;
  repeat
    if (zeichen >= 'a') and (zeichen <= 's') then
    begin
      slot := Ord(zeichen) - Ord('a') + 2;
      datei := pfad + 'b' + nummer + zeichen + '.jpg';
      if FileExists(datei) then
      begin
        bild := BildSlot(slot);
        if bild = nil then
          Continue;
        bild.Picture.LoadFromFile(datei);
        bild.Visible := True;
        bild.Hint := datei;
      end;
    end;
    Inc(zeichen);
  until zeichen = #122;
end;

procedure TBilderGalerieFrame.BeimVerlassen;
var
  i: Integer;
begin
  { Original clears picture payload for images 2..25 only; Image26 remains. }
  for i := 2 to 25 do
    BildSlot(i).Picture := nil;
end;

procedure TBilderGalerieFrame.BildAngeklickt(Sender: TObject);
var
  bild: TImage;
  nummer: Integer;
  beschriftung, auswahl: string;
begin
  if not (Sender is TImage) then
    Exit;
  bild := TImage(Sender);
  if Copy(bild.Name, 1, 5) <> 'Image' then
    Exit;
  nummer := StrToIntDef(Copy(bild.Name, 6, MaxInt), 0);
  if (nummer < 2) or (nummer > 26) then
    Exit;

  { The selection labels encode one-based gallery number and the historical
    component number in the suffix. They are retained as-is for compatibility. }
  Label95.Caption := 'ausgew' + #228 + 'hlt:';
  beschriftung := 'Bild ' + IntToStr(nummer - 1);
  auswahl := bild.Hint + '*' + IntToStr(nummer);
  if Trim(Label98.Caption) <> '' then
  begin
    Label94.Caption := beschriftung;
    Label97.Caption := auswahl;
  end
  else
  begin
    Label98.Caption := beschriftung;
    Label96.Caption := auswahl;
  end;
end;

initialization
  RegisterClass(TBilderGalerieFrame);

finalization
  UnRegisterClass(TBilderGalerieFrame);

end.
