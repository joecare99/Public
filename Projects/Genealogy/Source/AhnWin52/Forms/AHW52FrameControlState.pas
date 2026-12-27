unit AHW52FrameControlState;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls;

type
  TFrameControlState = class(TComponent)
  private
    type
      TEntry = record
        Control: TControl;
        Visible, Enabled: Boolean;
      end;
  private
    FParent: TWinControl;
    FEntries: array of TEntry;
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
  public
    procedure CaptureAndHide(AParent: TWinControl; ADisable: Boolean);
    procedure Restore;
  end;

implementation

procedure TFrameControlState.Notification(AComponent: TComponent;
  Operation: TOperation);
var
  I: Integer;
begin
  inherited Notification(AComponent, Operation);
  if Operation <> opRemove then Exit;
  if AComponent = FParent then FParent := nil;
  for I := 0 to High(FEntries) do
    if AComponent = FEntries[I].Control then
      FEntries[I].Control := nil;
end;

procedure TFrameControlState.CaptureAndHide(AParent: TWinControl;
  ADisable: Boolean);
var
  I: Integer;
begin
  FParent := AParent;
  SetLength(FEntries, AParent.ControlCount);
  for I := 0 to High(FEntries) do
  begin
    FEntries[I].Control := AParent.Controls[I];
    FEntries[I].Visible := FEntries[I].Control.Visible;
    FEntries[I].Enabled := FEntries[I].Control.Enabled;
    FEntries[I].Control.FreeNotification(Self);
    if ADisable then FEntries[I].Control.Enabled := False;
    FEntries[I].Control.Visible := False;
  end;
end;

procedure TFrameControlState.Restore;
var
  I: Integer;
  Control: TControl;
begin
  for I := 0 to High(FEntries) do
  begin
    Control := FEntries[I].Control;
    if Control = nil then Continue;
    Control.RemoveFreeNotification(Self);
    if Control.Parent <> FParent then Continue;
    Control.Enabled := FEntries[I].Enabled;
    Control.Visible := FEntries[I].Visible;
  end;
  FEntries := nil;
  FParent := nil;
end;

end.
