unit AHNTextHint;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, StdCtrls, DBCtrls, Graphics, LCLType
  {$IFDEF WINDOWS}, LMessages, Windows, LazUTF8{$ENDIF};

type
  { LCL publishes TextHint on TDBEdit/TEdit; the database combo box needs the
    property exposed for streaming the Delphi-compatible forms. }
  TTextHintDBComboBox = class(TDBComboBox)
  published
    property TextHint;
  end;

  { On Windows LCL uses the native cue banner, which is not displayed on
    read-only controls. The reference forms draw the hint themselves, so
    these descendants paint it after the control has painted itself. }
  TTextHintEdit = class(TEdit)
  private
    {$IFDEF WINDOWS}
    FHinweis: string;
    {$ENDIF}
  protected
    {$IFDEF WINDOWS}
    function GetTextHint: TTranslateString; override;
    procedure SetTextHint(const AValue: TTranslateString); override;
    procedure WMPaint(var Message: TLMPaint); message LM_PAINT;
    {$ENDIF}
  end;

  TTextHintDBEdit = class(TDBEdit)
  private
    {$IFDEF WINDOWS}
    FHinweis: string;
    {$ENDIF}
  protected
    {$IFDEF WINDOWS}
    function GetTextHint: TTranslateString; override;
    procedure SetTextHint(const AValue: TTranslateString); override;
    procedure WMPaint(var Message: TLMPaint); message LM_PAINT;
    {$ENDIF}
  end;

implementation

{$IFDEF WINDOWS}
procedure ZeichneTextHint(ADC: HDC; AHandle: HWND; AFont: TFont;
  const ATextHint: string; AAbstand: Integer);
var
  DC: HDC;
  R: TRect;
  SaveIndex: Integer;
  Text: UnicodeString;
begin
  if (AHandle = 0) or (ATextHint = '') or
    (GetWindowTextLengthW(AHandle) <> 0) then Exit;
  if ADC <> 0 then
    DC := ADC
  else
  begin
    DC := GetDC(AHandle);
    if DC = 0 then Exit;
  end;
  try
    SaveIndex := SaveDC(DC);
    if SaveIndex = 0 then Exit;
    try
      R := Default(TRect);
      GetClientRect(AHandle, R);
      Inc(R.Left, AAbstand);
      Dec(R.Right, 2);
      SelectObject(DC, AFont.Handle);
      SetBkMode(DC, TRANSPARENT);
      SetTextColor(DC, ColorToRGB(clGrayText));
      Text := UTF8ToUTF16(ATextHint);
      DrawTextW(DC, PWideChar(Text), Length(Text), R,
        DT_SINGLELINE or DT_VCENTER or DT_NOPREFIX);
    finally
      RestoreDC(DC, SaveIndex);
    end;
  finally
    if ADC = 0 then ReleaseDC(AHandle, DC);
  end;
end;

function TTextHintEdit.GetTextHint: TTranslateString;
begin
  Result := FHinweis;
end;

procedure TTextHintEdit.SetTextHint(const AValue: TTranslateString);
begin
  if FHinweis = AValue then Exit;
  FHinweis := AValue;
  if HandleAllocated then Invalidate;
end;

procedure TTextHintEdit.WMPaint(var Message: TLMPaint);
begin
  inherited;
  ZeichneTextHint(Message.DC, Handle, Font, FHinweis, 4);
end;

function TTextHintDBEdit.GetTextHint: TTranslateString;
begin
  Result := FHinweis;
end;

procedure TTextHintDBEdit.SetTextHint(const AValue: TTranslateString);
begin
  if FHinweis = AValue then Exit;
  FHinweis := AValue;
  if HandleAllocated then Invalidate;
end;

procedure TTextHintDBEdit.WMPaint(var Message: TLMPaint);
begin
  inherited;
  ZeichneTextHint(Message.DC, Handle, Font, FHinweis, 2);
end;
{$ENDIF}

initialization
  Classes.RegisterClass(TTextHintDBComboBox);
  Classes.RegisterClass(TTextHintEdit);
  Classes.RegisterClass(TTextHintDBEdit);

end.
