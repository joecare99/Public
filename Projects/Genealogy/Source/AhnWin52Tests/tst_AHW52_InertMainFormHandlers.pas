unit tst_AHW52_InertMainFormHandlers;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52MainFormProgressLabelReset = class(TTestCase)
  published
    procedure TestLab18einResetsAndShowsProgressLabels;
  end;

implementation

uses
  AHNBearbeiten, Controls, Forms, StdCtrls;

procedure TTestAHW52MainFormProgressLabelReset.
  TestLab18einResetsAndShowsProgressLabels;
var
  editFrame: TBearbeitenFrame;
begin
  Application.Initialize;
  editFrame := TBearbeitenFrame.Create(nil);
  try
    editFrame.lblWert18.Caption := 'stale progress';
    editFrame.lblWert18.Visible := False;
    editFrame.lblWert19.Caption := 'unchanged';
    editFrame.lblWert19.Visible := False;

    editFrame.ShowProgress;

    AssertTrue(editFrame.lblWert18.Visible);
    AssertEquals('0 %', editFrame.lblWert18.Caption);
    AssertTrue(editFrame.lblWert19.Visible);
    AssertEquals('unchanged', editFrame.lblWert19.Caption);
  finally
    editFrame.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52MainFormProgressLabelReset);

end.
