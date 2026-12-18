unit AHNTextHint;

interface

uses
  Windows, Messages, SysUtils, Classes, Controls, StdCtrls, Graphics;

type
  TTextHintEdit = class(TEdit)
  private
    FTextHint: string;
    procedure SetTextHint(const Value: string);
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  published
    property TextHint: string read FTextHint write SetTextHint;
  end;

implementation

procedure TTextHintEdit.SetTextHint(const Value: string);
begin
  if FTextHint = Value then Exit;
  FTextHint := Value;
  if HandleAllocated then
    Invalidate;
end;

procedure TTextHintEdit.WMPaint(var Message: TWMPaint);
var
  DC: HDC;
  R: TRect;
  SaveIndex: Integer;
begin
  inherited;
  if (FTextHint = '') or (Text <> '') then Exit;
  DC := GetDC(Handle);
  if DC = 0 then Exit;
  try
    SaveIndex := SaveDC(DC);
    if SaveIndex = 0 then Exit;
    try
      Windows.GetClientRect(Handle, R);
      Inc(R.Left, 4);
      Dec(R.Right, 2);
      SelectObject(DC, Font.Handle);
      SetBkMode(DC, TRANSPARENT);
      SetTextColor(DC, ColorToRGB(clGrayText));
      Windows.DrawText(DC, PChar(FTextHint), Length(FTextHint), R,
        DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX);
    finally
      RestoreDC(DC, SaveIndex);
    end;
  finally
    ReleaseDC(Handle, DC);
  end;
end;

initialization
  RegisterClass(TTextHintEdit);

finalization
  UnRegisterClass(TTextHintEdit);

end.
