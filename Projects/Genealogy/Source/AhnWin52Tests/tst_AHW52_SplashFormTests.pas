unit tst_AHW52_SplashFormTests;

{$mode objfpc}{$H+}
{$WARN 5024 OFF}

interface

uses
  fpcunit, testregistry, Forms;

type
  TTestAHW52SplashForm = class(TTestCase)
  private
    FCloseEventCount: Integer;
    procedure RecordFormClose(Sender: TObject; var CloseAction: TCloseAction);
  published
    procedure TestStreamsReferenceComponentsAndTimer;
  end;

implementation

uses
  Classes, AHNSplash;

procedure TTestAHW52SplashForm.RecordFormClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  Inc(FCloseEventCount);
  CloseAction := caHide;
end;

procedure TTestAHW52SplashForm.TestStreamsReferenceComponentsAndTimer;
const
  ReferenceNames: array[0..8] of string = (
    'lblProgrammname', 'lblAutor', 'lblStrasse', 'lblOrt', 'lblEmail',
    'imgGalerie', 'lblCopyright', 'tmrWert1', 'imgPersonenbild');
var
  Form: TForm8;
  Name: string;
begin
  Application.Initialize;
  FCloseEventCount := 0;
  Form := TForm8.Create(nil);
  try
    for Name in ReferenceNames do
      AssertNotNull(Name, Form.FindComponent(Name));
    AssertEquals('AHNENWIN 5.2', Form.lblProgrammname.Caption);
    AssertEquals('Hallo, Grüß Gott', Form.Caption);
    AssertEquals('Dr. Heribert Reitmeier & Joe Care', Form.lblAutor.Caption);
    AssertEquals('Perlacher Str. 122 e', Form.lblStrasse.Caption);
    AssertEquals('D-81539 München', Form.lblOrt.Caption);
    AssertEquals('E-Mail: Reitmeier.Heribert@t-online.de', Form.lblEmail.Caption);
    AssertEquals('© 1998-2026', Form.lblCopyright.Caption);
    AssertTrue('The port-specific auto-close timer must be bound.',
      Assigned(Form.tmrWert1.OnTimer));
    Form.OnClose := @RecordFormClose;
    Form.tmrWert1Timer(Form);
    AssertEquals('The timer callback should close the splash form.',
      1, FCloseEventCount);
  finally
    Form.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52SplashForm);

end.
