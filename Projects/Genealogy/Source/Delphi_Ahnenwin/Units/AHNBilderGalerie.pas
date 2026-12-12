unit AHNBilderGalerie;

{-------------------------------------------------------------------------------
  W3 frame pilot / Zielarchitektur Schritt 7: gallery view for the Pictures
  tab (TabSheet9).

  The frame owns only gallery controls and their local view work: hiding and
  loading image slots, writing captions, saving the two pictures and clearing
  them on tab exit. All rules (caption text, historical a..y scan, selection,
  question and swap order) live in AHNBilderGalerieVM. The frame has no hidden
  access to global Form1 and does not read DataModule2; the host passes the
  context through the neutral lists of AHNBilderGalerieSignale.

  Host -> Meldung -> VM -> Aktion -> View; the click goes back View -> VM ->
  Host. The only unit marrying the three sides is AHNBilderGalerieVerdrahtung.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, ExtCtrls, StdCtrls, Forms, Controls, JPEG,
  AHNBilderGalerieSignale, AHNBilderGalerieVM;

type
  TBilderGalerieFrame = class(TFrame)
  private
    FVM: TBilderGalerieViewModel;
    FKlickListe: TBilderGalerieKlickListe;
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
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    { Kompatibilitaets-Wrapper fuer Tests: sie rufen das VM direkt auf; der
      Produktionshost meldet ueber GalerieKontextEreignisse bzw.
      GalerieVerlassenEreignisse. }
    procedure ZeigeBilder(const ADatenPfad: string; ANummer: Integer;
      const ANachname, AVorname: AnsiString);
    procedure BeimVerlassen;
    { Der View kennt sein ViewModel und abonniert dessen Aktionslisten. }
    procedure VerbindeViewModel(AVM: TBilderGalerieViewModel);
    procedure ViewTextAusfuehren(Sender: TObject; const AText: AnsiString);
    procedure ViewBilderAusfuehren(Sender: TObject;
      const ABilder: TBilderGalerieBildArray);
    procedure ViewLeerenAusfuehren(Sender: TObject);
    procedure ViewAuswahlAusfuehren(Sender: TObject;
      const AAuswahl: TBilderGalerieAuswahl);
    procedure ViewTauschAusfuehren(Sender: TObject;
      const ATausch: TBilderGalerieTausch);
    property VM: TBilderGalerieViewModel read FVM;
    { Vom View ausgehende Meldung; das VM abonniert sie. }
    property KlickEreignisse: TBilderGalerieKlickListe read FKlickListe;
  end;

implementation

{$R ..\Forms\BilderGalerie.dfm}

constructor TBilderGalerieFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FKlickListe := TBilderGalerieKlickListe.Create;
end;

destructor TBilderGalerieFrame.Destroy;
begin
  { Erst abbestellen, dann deaktivieren - sonst bleibt ein TMethod-Zeiger
    auf diesen Frame bzw. seine Liste haengen. }
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTextAusfuehren);
    FVM.AktionBilder.Abbestellen(ViewBilderAusfuehren);
    FVM.AktionLeeren.Abbestellen(ViewLeerenAusfuehren);
    FVM.AktionAuswahl.Abbestellen(ViewAuswahlAusfuehren);
    FVM.AktionTausch.Abbestellen(ViewTauschAusfuehren);
    { Das VM bestellt sich in Destroy von FKlickListe ab. }
    FVM.Free;
    FVM := nil;
  end;
  FKlickListe.Free;
  inherited Destroy;
end;

procedure TBilderGalerieFrame.VerbindeViewModel(AVM: TBilderGalerieViewModel);
begin
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTextAusfuehren);
    FVM.AktionBilder.Abbestellen(ViewBilderAusfuehren);
    FVM.AktionLeeren.Abbestellen(ViewLeerenAusfuehren);
    FVM.AktionAuswahl.Abbestellen(ViewAuswahlAusfuehren);
    FVM.AktionTausch.Abbestellen(ViewTauschAusfuehren);
    FVM.Free;
  end;
  FVM := AVM;
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abonnieren(ViewTextAusfuehren);
    FVM.AktionBilder.Abonnieren(ViewBilderAusfuehren);
    FVM.AktionLeeren.Abonnieren(ViewLeerenAusfuehren);
    FVM.AktionAuswahl.Abonnieren(ViewAuswahlAusfuehren);
    FVM.AktionTausch.Abonnieren(ViewTauschAusfuehren);
  end;
end;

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
begin
  if Assigned(FVM) then
    FVM.KontextEingetroffen(Self, ADatenPfad, ANummer, ANachname, AVorname);
end;

procedure TBilderGalerieFrame.BeimVerlassen;
begin
  if Assigned(FVM) then
    FVM.VerlassenEingetroffen(Self);
end;

procedure TBilderGalerieFrame.ViewTextAusfuehren(Sender: TObject;
  const AText: AnsiString);
begin
  Label72.Caption := AText;
end;

procedure TBilderGalerieFrame.ViewBilderAusfuehren(Sender: TObject;
  const ABilder: TBilderGalerieBildArray);
var
  i, slot: Integer;
  bild: TImage;
begin
  { Original: images 2..25 are hidden (Image22 twice), Image26 is left
    untouched; the files delivered by the VM are then loaded and shown. }
  for slot := 2 to 25 do
    BildSlot(slot).Visible := False;
  Image22.Visible := False;
  for i := 0 to High(ABilder) do
  begin
    bild := BildSlot(ABilder[i].Slot);
    if bild <> nil then
    begin
      bild.Picture.LoadFromFile(ABilder[i].Datei);
      bild.Visible := True;
      bild.Hint := ABilder[i].Datei;
    end;
  end;
end;

procedure TBilderGalerieFrame.ViewLeerenAusfuehren(Sender: TObject);
var
  i: Integer;
begin
  { Original clears picture payload for images 2..25 only; Image26 remains. }
  for i := 2 to 25 do
    BildSlot(i).Picture := nil;
end;

procedure TBilderGalerieFrame.ViewAuswahlAusfuehren(Sender: TObject;
  const AAuswahl: TBilderGalerieAuswahl);
begin
  if gl94 in AAuswahl.Felder then
    Label94.Caption := AAuswahl.Label94;
  if gl95 in AAuswahl.Felder then
    Label95.Caption := AAuswahl.Label95;
  if gl96 in AAuswahl.Felder then
    Label96.Caption := AAuswahl.Label96;
  if gl97 in AAuswahl.Felder then
    Label97.Caption := AAuswahl.Label97;
  if gl98 in AAuswahl.Felder then
    Label98.Caption := AAuswahl.Label98;
end;

procedure TBilderGalerieFrame.ViewTauschAusfuehren(Sender: TObject;
  const ATausch: TBilderGalerieTausch);
var
  erstesBild, zweitesBild: TImage;
begin
  erstesBild := BildSlot(ATausch.ErsterSlot);
  zweitesBild := BildSlot(ATausch.ZweiterSlot);
  if (erstesBild = nil) or (zweitesBild = nil) then
    Exit;
  { Preserve the original order and TPicture.SaveToFile semantics. }
  erstesBild.Picture.SaveToFile(ATausch.ZweiteDatei);
  zweitesBild.Picture.SaveToFile(ATausch.ErsteDatei);
end;

procedure TBilderGalerieFrame.BildAngeklickt(Sender: TObject);
var
  bild: TImage;
  nummer: Integer;
begin
  if not (Sender is TImage) then
    Exit;
  bild := TImage(Sender);
  if Copy(bild.Name, 1, 5) <> 'Image' then
    Exit;
  nummer := StrToIntDef(Copy(bild.Name, 6, MaxInt), 0);
  if (nummer < 2) or (nummer > 26) then
    Exit;
  { Der Sender der Meldung bleibt wie im alten Host-Callback der Frame. }
  FKlickListe.Melden(Self, nummer, bild.Hint);
end;

initialization
  RegisterClass(TBilderGalerieFrame);

finalization
  UnRegisterClass(TBilderGalerieFrame);

end.
