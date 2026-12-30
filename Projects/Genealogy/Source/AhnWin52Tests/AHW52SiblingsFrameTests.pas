unit AHW52SiblingsFrameTests;

{$mode objfpc}{$H+}

interface

uses
  AHNGeschwister, Controls, fpcunit, testregistry;

type
  TTestAHW52SiblingsFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsSiblingsFrameAndPreservesGridProperties;
  end;

implementation

uses
  Forms, AHNHauptfenster;

procedure TTestAHW52SiblingsFrame.
  TestMainFormStreamsSiblingsFrameAndPreservesGridProperties;
var
  mainForm: TAHNHauptfenster;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    AssertTrue('TabSheet5 should stream its production siblings frame.',
      Assigned(mainForm.GeschwisterFrame));
    AssertTrue('The siblings frame should be parented by TabSheet5.',
      mainForm.GeschwisterFrame.Parent = mainForm.Tabs[4]);
    AssertEquals('The siblings tab caption should remain unchanged.',
      'Geschwister', mainForm.Tabs[4].Caption);
    AssertEquals('The siblings tab image index should remain unchanged.',
      4, mainForm.Tabs[4].ImageIndex);
    AssertEquals('The frame should own the original five tab controls.',
      5, mainForm.GeschwisterFrame.ComponentCount);
    AssertTrue('The grid should use the reference popup menu.',
      mainForm.GeschwisterFrame.grdGeschwister.PopupMenu =
        mainForm.GeschwisterFrame.pmnGeschwister);
    AssertTrue('The brother item should be bound to the reference handler.',
      mainForm.GeschwisterFrame.mniBruderHinzufuegen.OnClick =
        @mainForm.GeschwisterFrame.BruderHinzufuegenClick);
    AssertTrue('The sister item should be bound to the reference handler.',
      mainForm.GeschwisterFrame.mniSchwesterHinzufuegen.OnClick =
        @mainForm.GeschwisterFrame.SchwesterHinzufuegenClick);
    AssertEquals('The caption label should retain its original horizontal position.',
      267, mainForm.GeschwisterFrame.lblWert26.Left);
    AssertEquals('The caption label should retain its original vertical position.',
      36, mainForm.GeschwisterFrame.lblWert26.Top);
    AssertEquals('The grid should retain its original horizontal position.',
      260, mainForm.GeschwisterFrame.grdGeschwister.Left);
    AssertEquals('The grid should retain its original vertical position.',
      105, mainForm.GeschwisterFrame.grdGeschwister.Top);
    AssertEquals('The grid should retain its original width.',
      531, mainForm.GeschwisterFrame.grdGeschwister.Width);
    AssertEquals('The grid should retain its original height.',
      408, mainForm.GeschwisterFrame.grdGeschwister.Height);
    AssertEquals('The first column should retain its width.',
      72, mainForm.GeschwisterFrame.grdGeschwister.ColWidths[0]);
    AssertEquals('The name column should retain its width.',
      327, mainForm.GeschwisterFrame.grdGeschwister.ColWidths[1]);
    AssertEquals('The birth-year column should retain its width.',
      85, mainForm.GeschwisterFrame.grdGeschwister.ColWidths[2]);
    AssertEquals('The additional data column should retain its width.',
      85, mainForm.GeschwisterFrame.grdGeschwister.ColWidths[3]);
    AssertEquals('The ID column should retain its width.',
      44, mainForm.GeschwisterFrame.grdGeschwister.ColWidths[4]);
    AssertEquals('The grid should retain its activation hint.',
      'Doppelclick auf Name (oder Eingabetaste) wechselt zur ausgewählten Person',
      mainForm.GeschwisterFrame.grdGeschwister.Hint);
    AssertEquals('The grid should retain its initial row count.',
      1, mainForm.GeschwisterFrame.grdGeschwister.RowCount);
    AssertTrue('The grid double-click event should belong to the frame.',
      mainForm.GeschwisterFrame.grdGeschwister.OnDblClick =
        @mainForm.GeschwisterFrame.GeschwisterDoppelklick);
    AssertTrue('Tab enter should dispatch through the siblings frame.',
      mainForm.Tabs[4].OnEnter =
        @mainForm.GeschwisterFrame.TabSheet5Enter);
  finally
    mainForm.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52SiblingsFrame);

end.
