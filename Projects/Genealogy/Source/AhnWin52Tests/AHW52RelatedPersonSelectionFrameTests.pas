unit AHW52RelatedPersonSelectionFrameTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHNSuche, AHNSucheAktionen, Classes, Controls, fpcunit, testregistry;

type
  TTestAHW52RelatedPersonSelectionFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsHiddenRelatedSelectionFrame;
    procedure TestDelphiTitlesAndBinding;
    procedure TestDelphiSearchActions;
  end;

implementation

uses
  Forms, BufDataset, AHNSucheVM, AHNHauptfenster, AHW52BufDataset;
type
  TSucheAktionenProbe = class(TInterfacedObject, ISucheAktionen)
  public
    Selected, Cancelled, Filtered: Integer;
    procedure SuchtrefferAuswaehlen;
    procedure SucheAbbrechen;
    procedure SuchfilterOeffnen;
  end;

procedure TSucheAktionenProbe.SuchtrefferAuswaehlen;
begin
  Inc(Selected);
end;

procedure TSucheAktionenProbe.SucheAbbrechen;
begin
  Inc(Cancelled);
end;

procedure TSucheAktionenProbe.SuchfilterOeffnen;
begin
  Inc(Filtered);
end;

procedure TTestAHW52RelatedPersonSelectionFrame.
  TestMainFormStreamsHiddenRelatedSelectionFrame;
var
  mainForm: TAHNHauptfenster;
  expectedFields: array[0..8] of string;
  columnIndex: Integer;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    AssertTrue('TabSheet7 should stream its production related-selection frame.',
      Assigned(mainForm.RelatedPersonSelectionFrame));
    AssertTrue('The related-selection frame should be parented by TabSheet7.',
      mainForm.RelatedPersonSelectionFrame.Parent =
        mainForm.RelatedPersonSelectionTab);
    AssertEquals('The hidden tab should retain its image index.',
      6, mainForm.RelatedPersonSelectionTab.ImageIndex);
    AssertFalse('The secondary-selection tab should remain hidden.',
      mainForm.RelatedPersonSelectionTab.TabVisible);
    AssertEquals('The frame should own the controls and local source.',
      3, mainForm.RelatedPersonSelectionFrame.ComponentCount);

    AssertEquals('The label should retain its original horizontal position.',
      45, mainForm.RelatedPersonSelectionFrame.lblSuchTitel.Left);
    AssertEquals('The label should retain its original vertical position.',
      20, mainForm.RelatedPersonSelectionFrame.lblSuchTitel.Top);
    AssertEquals('The grid should retain its original horizontal position.',
      41, mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.Left);
    AssertEquals('The grid should retain its original vertical position.',
      64, mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.Top);
    AssertEquals('The grid should retain its original width.',
      955, mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.Width);
    AssertEquals('The grid should retain its original height.',
      577, mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.Height);
    AssertEquals('The grid should retain its original activation hint.',
      'Auswahl durch Doppelclick auf Name oder <ENTER>;  Schließen auch mit <ESC>',
      mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.Hint);

    expectedFields[0] := 'Nummer';
    expectedFields[1] := 'Name';
    expectedFields[2] := 'Vornamen';
    expectedFields[3] := 'Gebjahr';
    expectedFields[4] := 'Gebort';
    expectedFields[5] := 'Taufjahr';
    expectedFields[6] := 'Taufort';
    expectedFields[7] := 'Stjahr';
    expectedFields[8] := 'IDNR';
    AssertEquals('The related-selection grid should retain its nine columns.',
      Length(expectedFields),
      mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.Columns.Count);
    for columnIndex := Low(expectedFields) to High(expectedFields) do
      AssertEquals('The original grid field order should be preserved.',
        expectedFields[columnIndex],
        mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.Columns[columnIndex].FieldName);

    AssertTrue('The grid double-click event should belong to the frame.',
      mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.OnDblClick =
        @mainForm.RelatedPersonSelectionFrame.grdSuchtrefferDblClick);
    AssertTrue('The hidden tab should route entry to the frame.',
      mainForm.RelatedPersonSelectionTab.OnEnter =
        @mainForm.RelatedPersonSelectionFrame.TabSheet7Enter);
    AssertTrue('The hidden tab should route mouse-down to the frame.',
      mainForm.RelatedPersonSelectionTab.OnMouseDown =
        @mainForm.RelatedPersonSelectionFrame.TabSheet7MouseDown);
    AssertTrue('No dataset should be opened by the frame extraction.',
      mainForm.RelatedPersonSelectionFrame.dscSuche.DataSet = nil);
    AssertTrue(mainForm.RelatedPersonSelectionFrame.grdSuchtreffer.DataSource =
      mainForm.RelatedPersonSelectionFrame.dscSuche);
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52RelatedPersonSelectionFrame.TestDelphiTitlesAndBinding;
var
  Frame: TSucheFrame;
  Data: TBufDataset;
begin
  AssertEquals('namgeb', TSucheViewModel.IndexName);
  AssertEquals('Ist CARE Joe blutsverwandt mit:',
    TSucheViewModel.TitelAus(staVerwandt, 'CARE', 'Joe', '', '', False));
  AssertEquals('Verbindung von CARE Joe',
    TSucheViewModel.TitelAus(staVerbindung, 'CARE', 'Joe', '', '', False));
  AssertEquals('Kind von CARE Joe u. MAYER Susanne',
    TSucheViewModel.TitelAus(staKind, 'CARE', 'Joe', 'MAYER', 'Susanne', True));
  AssertEquals('Kind von CARE Joe',
    TSucheViewModel.TitelAus(staKind, 'CARE', 'Joe', 'MAYER', 'Susanne', False));
  AssertEquals('Vater von CARE Joe',
    TSucheViewModel.TitelAus(staVater, 'CARE', 'Joe', '', '', False));
  AssertEquals('Mutter von CARE Joe',
    TSucheViewModel.TitelAus(staMutter, 'CARE', 'Joe', '', '', False));
  Application.Initialize;
  Frame := TSucheFrame.Create(nil);
  Data := TAHW52BufDataset.Create(nil);
  try
    Frame.BindeDaten(Data);
    AssertTrue(Frame.dscSuche.DataSet = Data);
    Frame.SetzeTitel(staKind, 'CARE', 'Joe', 'MAYER', 'Susanne', True);
    AssertEquals('Kind von CARE Joe u. MAYER Susanne', Frame.lblSuchTitel.Caption);
    Frame.SetzeTitel(staKind, 'MÜLLER', 'Zoë', 'ИВАНОВА', 'Мария', True);
    AssertEquals('Kind von MÜLLER Zoë u. ИВАНОВА Мария',
      Frame.lblSuchTitel.Caption);
    Frame.BindeDaten(nil);
    AssertNull(Frame.dscSuche.DataSet);
  finally
    Frame.Free;
    Data.Free;
  end;
end;

procedure TTestAHW52RelatedPersonSelectionFrame.TestDelphiSearchActions;
var
  Frame: TSucheFrame;
  Probe: TSucheAktionenProbe;
  Aktionen: ISucheAktionen;
  Key: Word;
begin
  Application.Initialize;
  Frame := TSucheFrame.Create(nil);
  Probe := TSucheAktionenProbe.Create;
  Aktionen := Probe;
  try
    Key := 13;
    Frame.grdSuchtrefferKeyDown(Frame.grdSuchtreffer, Key, []);
    AssertEquals(13, Key);
    Frame.SetzeSuchAktionen(Aktionen);
    Frame.grdSuchtreffer.OnDblClick(Frame.grdSuchtreffer);
    Key := 13;
    Frame.grdSuchtreffer.OnKeyDown(Frame.grdSuchtreffer, Key, []);
    AssertEquals(0, Key);
    Key := 27;
    Frame.grdSuchtreffer.OnKeyDown(Frame.grdSuchtreffer, Key, []);
    AssertEquals(0, Key);
    Key := 114;
    Frame.grdSuchtreffer.OnKeyDown(Frame.grdSuchtreffer, Key, []);
    AssertEquals(0, Key);
    Key := 40;
    Frame.grdSuchtreffer.OnKeyDown(Frame.grdSuchtreffer, Key, []);
    AssertEquals(40, Key);
    AssertEquals(2, Probe.Selected);
    AssertEquals(1, Probe.Cancelled);
    AssertEquals(1, Probe.Filtered);
    Frame.SetzeSuchAktionen(nil);
    Frame.grdSuchtreffer.OnDblClick(Frame.grdSuchtreffer);
    AssertEquals(2, Probe.Selected);
  finally
    Frame.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52RelatedPersonSelectionFrame);

end.
