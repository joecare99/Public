unit tst_AHW52_VerwandtschaftsgrafikFormTests;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52VerwandtschaftsgrafikForm = class(TTestCase)
  published
    procedure TestStreamsReferenceControls;
  end;

implementation

uses
  Forms, ExtCtrls, StdCtrls, AHNVerwandtschaftsgrafik;

procedure TTestAHW52VerwandtschaftsgrafikForm.TestStreamsReferenceControls;
var
  Form: TForm13;
begin
  Application.Initialize;
  Form := TForm13.Create(nil);
  try
    AssertTrue(Form.FindComponent('pntGrafik') is TPaintBox);
    AssertTrue(Form.FindComponent('panSteuerung') is TPanel);
    AssertTrue(Form.FindComponent('scrHorizontal') is TScrollBar);
    AssertTrue(Form.FindComponent('scrVertikal') is TScrollBar);
    AssertTrue(Form.FindComponent('memNotizen') is TMemo);
    AssertTrue(Form.FindComponent('lblStatus') is TLabel);
    AssertTrue(Assigned(Form.pntGrafik.OnPaint));
    AssertTrue(Assigned(Form.scrHorizontal.OnChange));
    AssertTrue(Assigned(Form.scrVertikal.OnChange));
  finally
    Form.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52VerwandtschaftsgrafikForm);

end.
