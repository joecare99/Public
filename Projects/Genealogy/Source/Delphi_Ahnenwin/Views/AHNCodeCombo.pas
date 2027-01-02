unit AHNCodeCombo;

interface

uses
  Windows, Messages, Classes, Controls, StdCtrls, DBCtrls, AHNTextHint;

type
  TCodeComboBox = class(TTextHintDBComboBox)
  private
    procedure ZeichneEintrag(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure DropDown; override;
    function Beschreibung(const AKuerzel: string): string; virtual; abstract;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetzeItemHoehe(AHoehe: Integer);
  end;

  TReligionComboBox = class(TCodeComboBox)
  protected
    function Beschreibung(const AKuerzel: string): string; override;
  end;

  TAdoptionComboBox = class(TCodeComboBox)
  private
    FUpdateData: TNotifyEvent;
    FAuswahlAusstehend: Boolean;
    procedure AktualisiereFeld(Sender: TObject);
  protected
    function Beschreibung(const AKuerzel: string): string; override;
  public
    constructor Create(AOwner: TComponent); override;
    property AuswahlAusstehend: Boolean read FAuswahlAusstehend
      write FAuswahlAusstehend;
  end;

  TGeschlechtComboBox = class(TCodeComboBox)
  protected
    function Beschreibung(const AKuerzel: string): string; override;
  end;

  TDatumTagComboBox = class(TCodeComboBox)
  protected
    procedure CreateWnd; override;
    function Beschreibung(const AKuerzel: string): string; override;
  end;

function BekenntnisBeschreibung(const AKuerzel: string): string;
function BekenntnisKuerzel(const AWert: string): string;

implementation

uses
  SysUtils;

type
  TBekenntnis = record
    Kuerzel: string;
    Beschreibung: string;
  end;

{ Bezeichnungen nach https://wiki-de.genealogy.net/Abk%C3%BCrzungen_von_Konfessionen }
const
  Bekenntnisse: array[0..27] of TBekenntnis = (
    (Kuerzel: 'ak'; Beschreibung: 'altkatholisch'),
    (Kuerzel: 'ap'; Beschreibung: 'apostolisch'),
    (Kuerzel: 'ba'; Beschreibung: 'baptistisch'),
    (Kuerzel: 'bd'; Beschreibung: 'buddhistisch'),
    (Kuerzel: 'ca'; Beschreibung: 'calvinistisch'),
    (Kuerzel: 'ev'; Beschreibung: 'evangelisch'),
    (Kuerzel: 'fr'; Beschreibung: 'franz'#246'sisch-reformiert'),
    (Kuerzel: 'go'; Beschreibung: 'griechisch-orthodox'),
    (Kuerzel: 'ht'; Beschreibung: 'Heilige der Letzten Tage'),
    (Kuerzel: 'is'; Beschreibung: 'islamisch'),
    (Kuerzel: 'jd'; Beschreibung: 'j'#252'disch'),
    (Kuerzel: 'ka'; Beschreibung: 'katholisch'),
    (Kuerzel: 'lt'; Beschreibung: 'evangelisch-lutherisch'),
    (Kuerzel: 'lu'; Beschreibung: 'lutherisch'),
    (Kuerzel: 'me'; Beschreibung: 'mennonitisch'),
    (Kuerzel: 'ml'; Beschreibung: 'muslimisch'),
    (Kuerzel: 'mt'; Beschreibung: 'methodistisch'),
    (Kuerzel: 'na'; Beschreibung: 'neuapostolisch'),
    (Kuerzel: 'ob'; Beschreibung: 'ohne Bekenntnis'),
    (Kuerzel: 'ox'; Beschreibung: 'orthodox'),
    (Kuerzel: 'pr'; Beschreibung: 'presbyterianisch'),
    (Kuerzel: 'rf'; Beschreibung: 'reformiert'),
    (Kuerzel: 'rk'; Beschreibung: 'r'#246'misch-katholisch'),
    (Kuerzel: 'ro'; Beschreibung: 'russisch-orthodox'),
    (Kuerzel: 'so'; Beschreibung: 'sonstige'),
    (Kuerzel: 'un'; Beschreibung: 'evangelisch-uniert'),
    (Kuerzel: 'wr'; Beschreibung: 'wallonisch-reformiert'),
    (Kuerzel: 'zj'; Beschreibung: 'Zeugen Jehovas')
  );

function BekenntnisBeschreibung(const AKuerzel: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(Bekenntnisse) to High(Bekenntnisse) do
    if SameText(Trim(AKuerzel), Bekenntnisse[I].Kuerzel) then
    begin
      Result := Bekenntnisse[I].Beschreibung;
      Exit;
    end;
end;

function BekenntnisKuerzel(const AWert: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(Bekenntnisse) to High(Bekenntnisse) do
    if SameText(Trim(AWert), Bekenntnisse[I].Kuerzel) or
      SameText(Trim(AWert), Bekenntnisse[I].Beschreibung) then
    begin
      Result := Bekenntnisse[I].Kuerzel;
      Exit;
    end;
end;

function TReligionComboBox.Beschreibung(const AKuerzel: string): string;
begin
  Result := BekenntnisBeschreibung(AKuerzel);
end;

function TAdoptionComboBox.Beschreibung(const AKuerzel: string): string;
begin
  if SameText(AKuerzel, 'V') then
    Result := 'Vater'
  else if SameText(AKuerzel, 'M') then
    Result := 'Mutter'
  else if SameText(AKuerzel, 'VM') then
    Result := 'Vater und Mutter'
  else if AKuerzel = '' then
    Result := 'keine Adoption erfasst'
  else
    Result := '';
end;

constructor TAdoptionComboBox.Create(AOwner: TComponent);
var
  Datenlink: TFieldDataLink;
begin
  inherited Create(AOwner);
  Datenlink := TFieldDataLink(Perform(CM_GETDATALINK, 0, 0));
  FUpdateData := Datenlink.OnUpdateData;
  Datenlink.OnUpdateData := AktualisiereFeld;
end;

procedure TAdoptionComboBox.AktualisiereFeld(Sender: TObject);
begin
  { Ein Dataset-Post darf die noch unvollstaendige Elternauswahl nicht speichern. }
  if not FAuswahlAusstehend and Assigned(FUpdateData) then
    FUpdateData(Sender);
end;

function TGeschlechtComboBox.Beschreibung(const AKuerzel: string): string;
begin
  if SameText(AKuerzel, 'm') then
    Result := 'm'#228'nnlich'
  else if SameText(AKuerzel, 'w') then
    Result := 'weiblich'
  else if SameText(AKuerzel, 'd') then
    Result := 'divers'
  else if AKuerzel = '' then
    Result := 'unbekannt'
  else
    Result := '';
end;

function TDatumTagComboBox.Beschreibung(const AKuerzel: string): string;
begin
  if SameText(AKuerzel, 'vo') then Result := 'vor'
  else if SameText(AKuerzel, 'na') then Result := 'nach'
  else if SameText(AKuerzel, 'ab') then Result := 'ab'
  else if SameText(AKuerzel, 'ca') or SameText(AKuerzel, 'um') then
    Result := 'ungef'#228'hr'
  else if SameText(AKuerzel, 'gs') then Result := 'gesch'#228'tzt'
  else if SameText(AKuerzel, 'er') then Result := 'errechnet'
  else Result := '';
end;

procedure TDatumTagComboBox.CreateWnd;
begin
  inherited CreateWnd;
  if Items.Count = 0 then
  begin
    Items.Add('vo');
    Items.Add('na');
    Items.Add('ab');
    Items.Add('ca');
    Items.Add('um');
    Items.Add('gs');
    Items.Add('er');
  end;
end;

constructor TCodeComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  OnDrawItem := ZeichneEintrag;
end;

procedure TCodeComboBox.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or CBS_OWNERDRAWFIXED or CBS_HASSTRINGS;
end;

procedure TCodeComboBox.SetzeItemHoehe(AHoehe: Integer);
begin
  if AHoehe < 1 then AHoehe := 1;
  ItemHeight := AHoehe;
end;

procedure TCodeComboBox.DropDown;
var
  I, Breite, TextBreite, Hoehe: Integer;
begin
  Canvas.Font.Assign(Font);
  Hoehe := Canvas.TextHeight('Ag') + 4;
  if Hoehe < ItemHeight then
    Hoehe := ItemHeight;
  SendMessage(Handle, CB_SETITEMHEIGHT, 0, Hoehe);
  Breite := Width;
  for I := 0 to Items.Count - 1 do
  begin
    TextBreite := Canvas.TextWidth('XX') + Canvas.TextWidth(
      Beschreibung(Items[I])) + GetSystemMetrics(SM_CXVSCROLL) + 24;
    if TextBreite > Breite then
      Breite := TextBreite;
  end;
  SendMessage(Handle, CB_SETDROPPEDWIDTH, Breite, 0);
  inherited DropDown;
end;

procedure TCodeComboBox.ZeichneEintrag(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  TextRechteck: TRect;
  Text: string;
  KuerzelBreite, AlterHintergrundmodus: Integer;
begin
  Canvas.FillRect(Rect);
  if (Index < 0) or (Index >= Items.Count) then
    Exit;
  KuerzelBreite := Canvas.TextWidth('XX');
  TextRechteck := Rect;
  Inc(TextRechteck.Left, 3);
  AlterHintergrundmodus := SetBkMode(Canvas.Handle, TRANSPARENT);
  try
    Text := Items[Index];
    if Text = '' then
      Text := '( )';
    DrawText(Canvas.Handle, PChar(Text), Length(Text), TextRechteck,
      DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX);
    Inc(TextRechteck.Left, KuerzelBreite + 12);
    Text := Beschreibung(Items[Index]);
    DrawText(Canvas.Handle, PChar(Text), Length(Text), TextRechteck,
      DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX or DT_END_ELLIPSIS);
  finally
    SetBkMode(Canvas.Handle, AlterHintergrundmodus);
  end;
end;

initialization
  RegisterClass(TReligionComboBox);
  RegisterClass(TAdoptionComboBox);
  RegisterClass(TGeschlechtComboBox);
  RegisterClass(TDatumTagComboBox);

end.
