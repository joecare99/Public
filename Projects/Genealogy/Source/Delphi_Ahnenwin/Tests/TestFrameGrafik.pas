unit TestFrameGrafik;

interface

uses
  TestFramework;

type
  TFrameGrafikTests = class(TTestCase)
  published
    procedure TestLabelWirdBeiJederAktivierungInvalidiert;
    procedure TestLabelUndShapeEigenschaftenBleibenUnveraendert;
  end;

implementation

uses
  Classes, Forms, Controls, StdCtrls, ExtCtrls, Graphics,
  AHNFrameGrafik;

type
  TInvalidateTrackingLabel = class(TLabel)
  public
    RepaintCount: Integer;
    procedure Repaint; override;
  end;

procedure TInvalidateTrackingLabel.Repaint;
begin
  Inc(RepaintCount);
  inherited Repaint;
end;

procedure TFrameGrafikTests.TestLabelWirdBeiJederAktivierungInvalidiert;
var
  frame: TFrame;
  labelControl: TInvalidateTrackingLabel;
  initialRepaintCount: Integer;
begin
  frame := TFrame.Create(nil);
  try
    labelControl := TInvalidateTrackingLabel.Create(frame);
    labelControl.Parent := frame;
    labelControl.Caption := 'Tagname';
    labelControl.Visible := True;
    initialRepaintCount := labelControl.RepaintCount;

    FrameGrafikBeimAktivieren(frame);
    FrameGrafikBeimAktivieren(frame);

    CheckEquals(initialRepaintCount + 2, labelControl.RepaintCount,
      'Label wird auch bei unveraenderter Caption bei jedem Eintritt sofort neu gezeichnet');
  finally
    frame.Free;
  end;
end;

procedure TFrameGrafikTests.TestLabelUndShapeEigenschaftenBleibenUnveraendert;
var
  frame: TFrame;
  transparentLabel, opaqueLabel: TLabel;
  shape: TShape;
  shapeBrushColor: TColor;
begin
  frame := TFrame.Create(nil);
  try
    transparentLabel := TLabel.Create(frame);
    transparentLabel.Parent := frame;
    transparentLabel.Visible := True;
    transparentLabel.Transparent := True;
    transparentLabel.ParentColor := False;
    transparentLabel.Color := clYellow;

    opaqueLabel := TLabel.Create(frame);
    opaqueLabel.Parent := frame;
    opaqueLabel.Transparent := False;
    opaqueLabel.ParentColor := False;
    opaqueLabel.Color := clAqua;

    shape := TShape.Create(frame);
    shape.Parent := frame;
    shape.Brush.Color := clRed;
    shape.Brush.Style := bsClear;
    shapeBrushColor := shape.Brush.Color;

    FrameGrafikBeimAktivieren(frame);

    Check(transparentLabel.Transparent,
      'Transparenz des Labels bleibt unveraendert');
    Check(not transparentLabel.ParentColor,
      'ParentColor des Labels bleibt unveraendert');
    CheckEquals(Integer(clYellow), Integer(transparentLabel.Color),
      'Farbe des transparenten Labels bleibt unveraendert');
    Check(not opaqueLabel.Transparent,
      'Bereits deckende Labels bleiben deckend');
    CheckEquals(Integer(clAqua), Integer(opaqueLabel.Color),
      'Eigene Hintergrundfarbe eines bereits deckenden Labels bleibt erhalten');
    Check(shape.Brush.Style = bsClear,
      'Absichtlich transparente Shapes behalten ihren Brush.Style');
    CheckEquals(Integer(shapeBrushColor), Integer(shape.Brush.Color),
      'Shape-Farbe bleibt erhalten');
  finally
    frame.Free;
  end;
end;

initialization
  RegisterTest(TFrameGrafikTests.Suite);

end.
