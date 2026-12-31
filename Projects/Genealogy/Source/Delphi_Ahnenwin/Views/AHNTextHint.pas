unit AHNTextHint;

interface

uses
  Windows, Messages, SysUtils, Classes, Controls, StdCtrls, Graphics, DBCtrls;

type
  TTextHintEdit = class(TEdit)
  private
    FTextHint: string;
    procedure SetTextHint(const Value: string);
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  published
    property TextHint: string read FTextHint write SetTextHint;
  end;

  TTextHintDBEdit = class(TDBEdit)
  private
    FTextHint: string;
    procedure SetTextHint(const Value: string);
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  published
    property TextHint: string read FTextHint write SetTextHint;
  end;

  TTextHintDBComboBox = class(TDBComboBox)
  private
    FTextHint: string;
    procedure SetTextHint(const Value: string);
  protected
    procedure Change; override;
    procedure ComboWndProc(var Message: TMessage; ComboWnd: HWND;
      ComboProc: Pointer); override;
  published
    property TextHint: string read FTextHint write SetTextHint;
  end;

implementation

uses
  AHNKonfiguration;

function TextHintFarbe(AHintergrund: TColor): COLORREF;
var
  Grau, Hintergrund: COLORREF;

  function MischeKanal(AGrau, AHintergrund: Byte): Byte;
  begin
    Result := (AGrau * 2 + AHintergrund) div 3;
  end;

begin
  Grau := ColorToRGB(clGrayText);
  Hintergrund := ColorToRGB(AHintergrund);
  Result := RGB(MischeKanal(GetRValue(Grau), GetRValue(Hintergrund)),
    MischeKanal(GetGValue(Grau), GetGValue(Hintergrund)),
    MischeKanal(GetBValue(Grau), GetBValue(Hintergrund)));
end;

procedure ZeichneTextHint(AHandle: HWND; AFont: TFont; AHintergrund: TColor;
  const ATextHint: string; AAbstand: Integer);
var
  DC: HDC;
  R: TRect;
  SaveIndex: Integer;
begin
  if not TextHintsAktiv or (AHandle = 0) or (ATextHint = '') or
    (GetWindowTextLength(AHandle) <> 0) then Exit;
  DC := GetDC(AHandle);
  if DC = 0 then Exit;
  try
    SaveIndex := SaveDC(DC);
    if SaveIndex = 0 then Exit;
    try
      Windows.GetClientRect(AHandle, R);
      Inc(R.Left, AAbstand);
      Dec(R.Right, 2);
      SelectObject(DC, AFont.Handle);
      SetBkMode(DC, TRANSPARENT);
      SetTextColor(DC, TextHintFarbe(AHintergrund));
      Windows.DrawText(DC, PChar(ATextHint), Length(ATextHint), R,
        DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX);
    finally
      RestoreDC(DC, SaveIndex);
    end;
  finally
    ReleaseDC(AHandle, DC);
  end;
end;

procedure TTextHintEdit.SetTextHint(const Value: string);
begin
  if FTextHint = Value then Exit;
  FTextHint := Value;
  if HandleAllocated then Invalidate;
end;

procedure TTextHintEdit.WMPaint(var Message: TWMPaint);
begin
  inherited;
  ZeichneTextHint(Handle, Font, Color, FTextHint, 4);
end;

procedure TTextHintDBEdit.SetTextHint(const Value: string);
begin
  if FTextHint = Value then Exit;
  FTextHint := Value;
  if HandleAllocated then Invalidate;
end;

procedure TTextHintDBEdit.WMPaint(var Message: TWMPaint);
begin
  inherited;
  ZeichneTextHint(Handle, Font, Color, FTextHint, 2);
end;

procedure TTextHintDBComboBox.SetTextHint(const Value: string);
begin
  if FTextHint = Value then Exit;
  FTextHint := Value;
  if HandleAllocated and (EditHandle <> 0) then
    InvalidateRect(EditHandle, nil, True);
end;

procedure TTextHintDBComboBox.Change;
begin
  inherited Change;
  if HandleAllocated and (EditHandle <> 0) then
    InvalidateRect(EditHandle, nil, True);
end;

procedure TTextHintDBComboBox.ComboWndProc(var Message: TMessage;
  ComboWnd: HWND; ComboProc: Pointer);
begin
  inherited ComboWndProc(Message, ComboWnd, ComboProc);
  if (Message.Msg = WM_PAINT) and (ComboWnd = EditHandle) then
    ZeichneTextHint(ComboWnd, Font, Color, FTextHint, 2);
end;

initialization
  RegisterClass(TTextHintEdit);
  RegisterClass(TTextHintDBEdit);
  RegisterClass(TTextHintDBComboBox);

finalization
  UnRegisterClass(TTextHintDBComboBox);
  UnRegisterClass(TTextHintDBEdit);
  UnRegisterClass(TTextHintEdit);

end.
