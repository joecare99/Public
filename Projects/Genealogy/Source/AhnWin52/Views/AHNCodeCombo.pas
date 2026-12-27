unit AHNCodeCombo;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, DBCtrls, Graphics, LCLType,
  AHNTextHint;

type
  { Two-column code/description combo box: the field value remains the short
    code, the drop-down paints the code in the left and its description in the
    right column. Mirrors the Delphi reference names in Views/AHNCodeCombo.pas. }
  TCodeComboBox = class(TTextHintDBComboBox)
  private
    procedure ZeichneEintrag(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure SetzeBreite;
  protected
    procedure Loaded; override;
    procedure DropDown; override;
    function Beschreibung(const AKuerzel: string): string; virtual; abstract;
    procedure FuelleEintraege; virtual; abstract;
  public
    constructor Create(AOwner: TComponent); override;
    procedure CodeStilAnwenden;
    procedure EintraegeAktualisieren;
    procedure SpaltenErmitteln(AIndex: Integer; out AKuerzel,
      ABeschreibung: string);
  end;

  TReligionComboBox = class(TCodeComboBox)
  protected
    function Beschreibung(const AKuerzel: string): string; override;
    procedure FuelleEintraege; override;
  end;

  TAdoptionComboBox = class(TCodeComboBox)
  protected
    function Beschreibung(const AKuerzel: string): string; override;
    procedure FuelleEintraege; override;
  end;

  TGeschlechtComboBox = class(TCodeComboBox)
  protected
    function Beschreibung(const AKuerzel: string): string; override;
    procedure FuelleEintraege; override;
  end;

  TDatumTagComboBox = class(TCodeComboBox)
  protected
    function Beschreibung(const AKuerzel: string): string; override;
    procedure FuelleEintraege; override;
  end;

function BekenntnisBeschreibung(const AKuerzel: string): string;
function BekenntnisKuerzel(const AWert: string): string;

implementation

type
  TBekenntnis = record
    Kuerzel: string;
    Beschreibung: string;
  end;

const
  Bekenntnisse: array[0..27] of TBekenntnis = (
    (Kuerzel: 'ak'; Beschreibung: 'altkatholisch'),
    (Kuerzel: 'ap'; Beschreibung: 'apostolisch'),
    (Kuerzel: 'ba'; Beschreibung: 'baptistisch'),
    (Kuerzel: 'bd'; Beschreibung: 'buddhistisch'),
    (Kuerzel: 'ca'; Beschreibung: 'calvinistisch'),
    (Kuerzel: 'ev'; Beschreibung: 'evangelisch'),
    (Kuerzel: 'fr'; Beschreibung: 'französisch-reformiert'),
    (Kuerzel: 'go'; Beschreibung: 'griechisch-orthodox'),
    (Kuerzel: 'ht'; Beschreibung: 'Heilige der Letzten Tage'),
    (Kuerzel: 'is'; Beschreibung: 'islamisch'),
    (Kuerzel: 'jd'; Beschreibung: 'jüdisch'),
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
    (Kuerzel: 'rk'; Beschreibung: 'römisch-katholisch'),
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
      Exit(Bekenntnisse[I].Beschreibung);
end;

function BekenntnisKuerzel(const AWert: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := Low(Bekenntnisse) to High(Bekenntnisse) do
    if SameText(Trim(AWert), Bekenntnisse[I].Kuerzel) or
       SameText(Trim(AWert), Bekenntnisse[I].Beschreibung) then
      Exit(Bekenntnisse[I].Kuerzel);
end;

function TReligionComboBox.Beschreibung(const AKuerzel: string): string;
begin
  Result := BekenntnisBeschreibung(AKuerzel);
end;

procedure TReligionComboBox.FuelleEintraege;
var
  I: Integer;
begin
  for I := Low(Bekenntnisse) to High(Bekenntnisse) do
    Items.Add(Bekenntnisse[I].Kuerzel);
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

procedure TAdoptionComboBox.FuelleEintraege;
begin
  Items.Add('');
  Items.Add('V');
  Items.Add('M');
  Items.Add('VM');
end;

function TGeschlechtComboBox.Beschreibung(const AKuerzel: string): string;
begin
  if SameText(AKuerzel, 'm') then
    Result := 'männlich'
  else if SameText(AKuerzel, 'w') then
    Result := 'weiblich'
  else if SameText(AKuerzel, 'd') then
    Result := 'divers'
  else if AKuerzel = '' then
    Result := 'unbekannt'
  else
    Result := '';
end;

procedure TGeschlechtComboBox.FuelleEintraege;
begin
  Items.Add('');
  Items.Add('m');
  Items.Add('w');
  Items.Add('d');
end;

function TDatumTagComboBox.Beschreibung(const AKuerzel: string): string;
begin
  if SameText(AKuerzel, 'vo') then Result := 'vor'
  else if SameText(AKuerzel, 'na') then Result := 'nach'
  else if SameText(AKuerzel, 'ab') then Result := 'ab'
  else if SameText(AKuerzel, 'ca') or SameText(AKuerzel, 'um') then
    Result := 'ungefähr'
  else if SameText(AKuerzel, 'gs') then Result := 'geschätzt'
  else if SameText(AKuerzel, 'er') then Result := 'errechnet'
  else Result := '';
end;

procedure TDatumTagComboBox.FuelleEintraege;
begin
  Items.Add('vo');
  Items.Add('na');
  Items.Add('ab');
  Items.Add('ca');
  Items.Add('um');
  Items.Add('gs');
  Items.Add('er');
end;

constructor TCodeComboBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CodeStilAnwenden;
end;

procedure TCodeComboBox.CodeStilAnwenden;
begin
  if Style <> csOwnerDrawEditableFixed then
    Style := csOwnerDrawEditableFixed;
  AutoComplete := False;
  if Sorted then
    Sorted := False;
  OnDrawItem := @ZeichneEintrag;
end;

procedure TCodeComboBox.Loaded;
begin
  inherited Loaded;
  EintraegeAktualisieren;
end;

procedure TCodeComboBox.EintraegeAktualisieren;
var
  I: Integer;
  OldText: string;
begin
  CodeStilAnwenden;
  OldText := Text;
  Items.BeginUpdate;
  try
    Items.Clear;
    FuelleEintraege;
  finally
    Items.EndUpdate;
  end;
  if ItemHeight <= 0 then
    ItemHeight := Abs(Font.Height) + 6;
  if DropDownCount < 8 then
    DropDownCount := 8;
  SetzeBreite;
  if (DataSource = nil) and (OldText <> '') then
  begin
    I := Items.IndexOf(OldText);
    if I >= 0 then
      ItemIndex := I
    else
      Text := OldText;
  end;
end;

procedure TCodeComboBox.SetzeBreite;
var
  I, W, MaxW: Integer;
  Bitmap: TBitmap;
begin
  MaxW := Width;
  Bitmap := TBitmap.Create;
  try
    try
      Bitmap.SetSize(1, 1);
      Bitmap.Canvas.Font.Assign(Font);
      W := Bitmap.Canvas.TextWidth('XX') +
        Bitmap.Canvas.TextWidth('( )') + 30;
      if W > MaxW then MaxW := W;
      for I := 0 to Items.Count - 1 do
      begin
        W := Bitmap.Canvas.TextWidth('XX') +
          Bitmap.Canvas.TextWidth(Beschreibung(Items[I])) + 30;
        if W > MaxW then MaxW := W;
      end;
    except
      MaxW := Width;
    end;
  finally
    Bitmap.Free;
  end;
  if MaxW < 120 then MaxW := 120;
  ItemWidth := MaxW;
end;

procedure TCodeComboBox.DropDown;
begin
  SetzeBreite;
  inherited DropDown;
end;

procedure TCodeComboBox.SpaltenErmitteln(AIndex: Integer; out AKuerzel,
  ABeschreibung: string);
begin
  AKuerzel := '';
  ABeschreibung := '';
  if (AIndex < 0) or (AIndex >= Items.Count) then Exit;
  AKuerzel := Items[AIndex];
  if AKuerzel = '' then AKuerzel := '( )';
  ABeschreibung := Beschreibung(Items[AIndex]);
end;

procedure TCodeComboBox.ZeichneEintrag(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  ACanvas: TCanvas;
  Kuerzel, Beschreibungstext: string;
  KuerzelBreite, Y: Integer;
begin
  if not (Control is TCustomComboBox) then Exit;
  ACanvas := TCustomComboBox(Control).Canvas;
  ACanvas.Font.Assign(Font);
  if LCLType.odSelected in State then
  begin
    ACanvas.Brush.Color := clHighlight;
    ACanvas.Font.Color := clHighlightText;
  end
  else
  begin
    ACanvas.Brush.Color := clWindow;
    ACanvas.Font.Color := clWindowText;
  end;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.FillRect(Rect);
  ACanvas.Brush.Style := bsClear;
  if (Index < 0) or (Index >= Items.Count) then Exit;
  SpaltenErmitteln(Index, Kuerzel, Beschreibungstext);
  KuerzelBreite := ACanvas.TextWidth('XX');
  if ACanvas.TextWidth('( )') > KuerzelBreite then
    KuerzelBreite := ACanvas.TextWidth('( )');
  Y := Rect.Top +
    (Rect.Bottom - Rect.Top - ACanvas.TextHeight(Kuerzel)) div 2;
  if Y < Rect.Top then Y := Rect.Top;
  ACanvas.TextOut(Rect.Left + 3, Y, Kuerzel);
  ACanvas.TextOut(Rect.Left + KuerzelBreite + 12, Y, Beschreibungstext);
end;

initialization
  RegisterClass(TReligionComboBox);
  RegisterClass(TAdoptionComboBox);
  RegisterClass(TGeschlechtComboBox);
  RegisterClass(TDatumTagComboBox);

end.
