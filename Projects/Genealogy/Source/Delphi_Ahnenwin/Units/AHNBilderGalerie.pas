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
  TBilderTauschFragenEvent = function(Sender: TObject;
    const AFrage: string): Boolean of object;
  TBilderTauschAbgeschlossenEvent = procedure(Sender: TObject;
    const AAnzeigeDatei: string) of object;

  TBilderGalerieFrame = class(TFrame)
  private
    FDatenPfad: string;
    FPersonenNummer: Integer;
    FNachname: AnsiString;
    FVorname: AnsiString;
    FErstesBild: TImage;
    FErsteDatei: string;
    FOnTauschFragen: TBilderTauschFragenEvent;
    FOnTauschAbgeschlossen: TBilderTauschAbgeschlossenEvent;
    function BildSlot(ANummer: Integer): TImage;
    procedure AuswahlZuruecksetzen;
    procedure TauscheBilder(const AZweiteDatei, AErsteDatei: string;
      AErstesBild, AZweitesBild: TImage);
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
    property OnTauschFragen: TBilderTauschFragenEvent read FOnTauschFragen
      write FOnTauschFragen;
    property OnTauschAbgeschlossen: TBilderTauschAbgeschlossenEvent
      read FOnTauschAbgeschlossen write FOnTauschAbgeschlossen;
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

  FDatenPfad := ADatenPfad;
  FPersonenNummer := ANummer;
  FNachname := ANachname;
  FVorname := AVorname;
  FErstesBild := nil;
  FErsteDatei := '';
  Label72.Caption := string(UmlautObercase(ANachname)) + ' ' + string(AVorname);
  nummer := IntToStr(ANummer);
  zeichen := 'a';
  repeat
    slot := Ord(zeichen) - Ord('a') + 2;
    datei := pfad + 'b' + nummer + zeichen + '.jpg';
    if FileExists(datei) then
    begin
      bild := BildSlot(slot);
      if bild <> nil then
      begin
        bild.Picture.LoadFromFile(datei);
        bild.Visible := True;
        bild.Hint := datei;
      end;
    end;
    Inc(zeichen);
  until zeichen = 'z';
end;

procedure TBilderGalerieFrame.BeimVerlassen;
var
  i: Integer;
begin
  { Original clears picture payload for images 2..25 only; Image26 remains. }
  for i := 2 to 25 do
    BildSlot(i).Picture := nil;
end;

procedure TBilderGalerieFrame.AuswahlZuruecksetzen;
begin
  Label94.Caption := '';
  Label95.Caption := '';
  Label96.Caption := '';
  Label97.Caption := '';
  Label98.Caption := '';
  FErstesBild := nil;
  FErsteDatei := '';
end;

procedure TBilderGalerieFrame.TauscheBilder(const AZweiteDatei, AErsteDatei: string;
  AErstesBild, AZweitesBild: TImage);
begin
  { Preserve the original order and TPicture.SaveToFile semantics: the first
    picture is written to the second file, then the second to the first. }
  AErstesBild.Picture.SaveToFile(AZweiteDatei);
  AZweitesBild.Picture.SaveToFile(AErsteDatei);
  ZeigeBilder(FDatenPfad, FPersonenNummer, FNachname, FVorname);
end;

procedure TBilderGalerieFrame.BildAngeklickt(Sender: TObject);
var
  bild, erstesBild: TImage;
  nummer: Integer;
  beschriftung, frage, ersteDatei: string;
begin
  if not (Sender is TImage) then
    Exit;
  bild := TImage(Sender);
  if Copy(bild.Name, 1, 5) <> 'Image' then
    Exit;
  nummer := StrToIntDef(Copy(bild.Name, 6, MaxInt), 0);
  if (nummer < 2) or (nummer > 26) then
    Exit;

  { Captions mirror the original. Selection state used for file writes is kept
    separately so display text does not become an operational API. }
  beschriftung := 'Bild ' + IntToStr(nummer - 1);
  if Trim(Label98.Caption) <> '' then
  begin
    Label95.Caption := 'ausgew' + #228 + 'hlt:';
    Label94.Caption := beschriftung;
    Label97.Caption := bild.Hint + '*' + IntToStr(nummer);
    if (FErstesBild = nil) or (FErsteDatei = '') or
       not Assigned(FOnTauschFragen) then
    begin
      AuswahlZuruecksetzen;
      Exit;
    end;
    frage := Label98.Caption + ' und ' + Label94.Caption + ' vertauschen ?';
    ersteDatei := FErsteDatei;
    erstesBild := FErstesBild;
    if FOnTauschFragen(Self, frage) then
    begin
      TauscheBilder(bild.Hint, ersteDatei, erstesBild, bild);
      if Assigned(FOnTauschAbgeschlossen) then
        FOnTauschAbgeschlossen(Self, bild.Hint);
    end;
    AuswahlZuruecksetzen;
  end
  else
  begin
    Label95.Caption := 'ausgew' + #228 + 'hlt:';
    Label98.Caption := beschriftung;
    Label96.Caption := bild.Hint + '*' + IntToStr(nummer);
    FErstesBild := bild;
    FErsteDatei := bild.Hint;
  end;
end;

initialization
  RegisterClass(TBilderGalerieFrame);

finalization
  UnRegisterClass(TBilderGalerieFrame);

end.
