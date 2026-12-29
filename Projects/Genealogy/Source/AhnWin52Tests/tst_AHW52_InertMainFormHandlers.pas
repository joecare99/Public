unit tst_AHW52_InertMainFormHandlers;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52InertMainFormHandlers = class(TTestCase)
  published
    procedure TestListingProvenNoOpHandlersLeaveFormStateUnchanged;
  end;

  TTestAHW52MainFormProgressLabelReset = class(TTestCase)
  published
    procedure TestLab18einResetsAndShowsProgressLabels;
  end;

implementation

uses
  AHNBearbeiten, AHNEhe, Controls, Forms, StdCtrls,
  SysUtils, frmAhnenWinMain;

procedure TTestAHW52InertMainFormHandlers.
  TestListingProvenNoOpHandlersLeaveFormStateUnchanged;
var
  mainForm: TForm1;
  relationshipsFrame: TEheFrame;
begin
  Application.Initialize;
  mainForm := TForm1.CreateNew(nil);
  relationshipsFrame := nil;
  try
    relationshipsFrame := TEheFrame.Create(nil);
    mainForm.Caption := 'Synthetic main form';
    mainForm.ModalResult := 0;

    relationshipsFrame.TabSheet4Show(nil);
    mainForm.ComboBox4DblClick(nil);
    mainForm.DBEdit8Change(nil);
    mainForm.DBEdit9Change(nil);
    mainForm.DBEdit10Change(nil);
    mainForm.DBEdit5MouseDown(mainForm, mbLeft, [], 0, 0);
    mainForm.DBLookupComboBox1Enter(nil);
    mainForm.DBLookupComboBox2Enter(nil);
    mainForm.DBLookupComboBox3Enter(nil);
    mainForm.DBLookupComboBox4Enter(nil);
    mainForm.DBLookupComboBox5Enter(nil);
    mainForm.DBLookupComboBox6Enter(nil);
    mainForm.DBLookupComboBox7Enter(nil);
    mainForm.DBLookupComboBox8Enter(nil);
    mainForm.DBLookupComboBox9Enter(nil);
    mainForm.DBLookupComboBox10Enter(nil);
    mainForm.DBLookupComboBox11Enter(nil);
    mainForm.drucken2Click(nil);

    if mainForm.Caption <> 'Synthetic main form' then
      raise Exception.Create('No-op handlers must preserve the form caption.');
    if mainForm.ModalResult <> 0 then
      raise Exception.Create('No-op handlers must preserve the modal result.');
  finally
    relationshipsFrame.Free;
    mainForm.Free;
  end;
end;

procedure TTestAHW52MainFormProgressLabelReset.
  TestLab18einResetsAndShowsProgressLabels;
var
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.CreateNew(nil);
  try
    mainForm.BearbeitenFrame := TBearbeitenFrame.Create(mainForm);
    mainForm.BearbeitenFrame.Parent := mainForm;
    mainForm.BearbeitenFrame.lblWert18.Caption := 'stale progress';
    mainForm.BearbeitenFrame.lblWert18.Visible := False;
    mainForm.BearbeitenFrame.lblWert19.Caption := 'unchanged';
    mainForm.BearbeitenFrame.lblWert19.Visible := False;

    mainForm.lab18ein(mainForm);

    AssertTrue(mainForm.BearbeitenFrame.lblWert18.Visible);
    AssertEquals('0 %', mainForm.BearbeitenFrame.lblWert18.Caption);
    AssertTrue(mainForm.BearbeitenFrame.lblWert19.Visible);
    AssertEquals('unchanged', mainForm.BearbeitenFrame.lblWert19.Caption);
  finally
    mainForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52InertMainFormHandlers);
  RegisterTest(TTestAHW52MainFormProgressLabelReset);

end.
