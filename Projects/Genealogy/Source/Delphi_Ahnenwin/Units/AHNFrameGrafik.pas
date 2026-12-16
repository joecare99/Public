unit AHNFrameGrafik;

interface

uses
  Controls, Forms;

{ Fordert beim Aktivieren eines Tabs ein erneutes Zeichnen der Controls im
  Frame an, ohne Caption, Farbe oder Transparenz zu veraendern. }
procedure FrameGrafikBeimAktivieren(AFrame: TFrame);

implementation

procedure InvalidiereControls(AParent: TWinControl);
var
  i: Integer;
  control: TControl;
begin
  for i := 0 to AParent.ControlCount - 1 do
  begin
    control := AParent.Controls[i];
    if control.Visible then
    begin
      { Labels and Shapes are non-windowed graphic controls. Repaint forces
        their paint immediately, even when Caption did not change. Native
        child windows redraw independently. }
      if control is TGraphicControl then
        control.Repaint;
      if control is TWinControl then
        InvalidiereControls(TWinControl(control));
    end;
  end;
end;

procedure FrameGrafikBeimAktivieren(AFrame: TFrame);
begin
  if AFrame = nil then
    Exit;

  { Caption-Zuweisungen loesen nur bei geaendertem Text ein Neuzeichnen aus.
    Beim erneuten Tab-Eintritt wird deshalb synchron neu gezeichnet. Die
    rekursive Schleife erfasst auch Controls in Untercontainern. }
  AFrame.Repaint;
  InvalidiereControls(AFrame);
end;

end.
