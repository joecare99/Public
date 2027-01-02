unit AHNBilderGalerie;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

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
{$IFnDEF FPC}
  JPEG,
{$ELSE}
{$ENDIF}
  SysUtils, Classes, ExtCtrls, StdCtrls, Forms, Controls,
  AHNBilderGalerieSignale, AHNBilderGalerieVM;

type
  TBilderGalerieFrame = class(TFrame)
  private
    FVM: TBilderGalerieViewModel;
    FKlickListe: TBilderGalerieKlickListe;
    function BildSlot(ANummer: Integer): TImage;
  published
    imgGalerie: TImage;
    imgWert3: TImage;
    imgWert4: TImage;
    imgWert5: TImage;
    imgWert6: TImage;
    imgWert7: TImage;
    imgWert8: TImage;
    imgWert9: TImage;
    imgWert10: TImage;
    imgWert11: TImage;
    imgWert12: TImage;
    imgWert13: TImage;
    imgWert14: TImage;
    imgWert15: TImage;
    imgWert16: TImage;
    imgWert17: TImage;
    imgWert18: TImage;
    imgWert19: TImage;
    imgWert20: TImage;
    imgWert21: TImage;
    imgWert22: TImage;
    imgWert23: TImage;
    imgWert24: TImage;
    imgWert25: TImage;
    imgWert26: TImage;
    lblWert94: TLabel;
    lblWert95: TLabel;
    lblWert96: TLabel;
    lblWert97: TLabel;
    lblWert98: TLabel;
    lblWert72: TLabel;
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
    2: Result := imgGalerie;
    3: Result := imgWert3;
    4: Result := imgWert4;
    5: Result := imgWert5;
    6: Result := imgWert6;
    7: Result := imgWert7;
    8: Result := imgWert8;
    9: Result := imgWert9;
    10: Result := imgWert10;
    11: Result := imgWert11;
    12: Result := imgWert12;
    13: Result := imgWert13;
    14: Result := imgWert14;
    15: Result := imgWert15;
    16: Result := imgWert16;
    17: Result := imgWert17;
    18: Result := imgWert18;
    19: Result := imgWert19;
    20: Result := imgWert20;
    21: Result := imgWert21;
    22: Result := imgWert22;
    23: Result := imgWert23;
    24: Result := imgWert24;
    25: Result := imgWert25;
    26: Result := imgWert26;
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
  lblWert72.Caption := AText;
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
  imgWert22.Visible := False;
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
    lblWert94.Caption := AAuswahl.Label94;
  if gl95 in AAuswahl.Felder then
    lblWert95.Caption := AAuswahl.Label95;
  if gl96 in AAuswahl.Felder then
    lblWert96.Caption := AAuswahl.Label96;
  if gl97 in AAuswahl.Felder then
    lblWert97.Caption := AAuswahl.Label97;
  if gl98 in AAuswahl.Felder then
    lblWert98.Caption := AAuswahl.Label98;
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
  { O3: die Slots hiessen frueher Image2..Image26; nach der Umbenennung
    traegt der Auswahl-Slot 'imgGalerie' und die uebrigen 'imgWertN'. Die
    Slotnummer wird weiterhin aus dem Namen abgeleitet. }
  if bild.Name = 'imgGalerie' then
    nummer := 2
  else if Copy(bild.Name, 1, 7) = 'imgWert' then
    nummer := StrToIntDef(Copy(bild.Name, 8, MaxInt), 0)
  else
    Exit;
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
