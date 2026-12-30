unit AHW52PersonTextFrameTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHNText, AHNTextAktionen, Controls, fpcunit, testregistry;

type
  TTestAHW52PersonTextFrame = class(TTestCase)
  published
    procedure TestMainFormStreamsPersonTextFrameAndPreservesBindings;
    procedure TestMemoExitRequestsInjectedAction;
    procedure TestReadOnlyHostSuppressesLegacySave;
    procedure TestDelphiTitlePriorityAndRawValues;
    procedure TestReadOnlyBindingDetachesLegacyDataSource;
    procedure TestEditableCommentPreservesVirtualFields;
  end;

implementation

uses
  Classes, SysUtils, DB, Forms, StdCtrls, ComCtrls, BufDataset, AHNHauptfenster,
  AHNTextVM, AHNVirtuelleFelder, AHW52BufDataset;
type
  TTextAktionenProbe = class(TInterfacedObject, ITextAktionen)
  public
    Count: Integer;
    procedure KommentarVerlassen;
  end;

procedure TTextAktionenProbe.KommentarVerlassen;
begin
  Inc(Count);
end;

procedure TTestAHW52PersonTextFrame.
  TestMainFormStreamsPersonTextFrameAndPreservesBindings;
var
  mainForm: TAHNHauptfenster;
  personTextFrame: TTextFrame;
  pageControl: TPageControl;
  tab: TTabSheet;
begin
  Application.Initialize;
  mainForm := TAHNHauptfenster.Create(nil);
  try
    personTextFrame := mainForm.FindComponent('TextFrame') as TTextFrame;
    AssertNotNull('The production main form should own the person-text frame.',
      personTextFrame);
    tab := personTextFrame.Parent as TTabSheet;
    pageControl := mainForm.FindComponent('pagWert1') as TPageControl;
    AssertNotNull('The production main form should expose its tab control.',
      pageControl);
    AssertTrue('The person-text frame should be parented by the text tab.',
      tab.PageControl = pageControl);
    AssertEquals('The text tab caption should remain unchanged.',
      'Text', tab.Caption);
    AssertEquals('The text tab image index should remain unchanged.',
      5, tab.ImageIndex);
    AssertEquals('The frame should own two controls and a local data source.',
      3, personTextFrame.ComponentCount);
    AssertEquals('The text label should retain its original horizontal position.',
      64, personTextFrame.lblTextTitel.Left);
    AssertEquals('The text memo should retain its original horizontal position.',
      64, personTextFrame.dbmKommentar.Left);
    AssertEquals('The text memo should retain its original vertical position.',
      53, personTextFrame.dbmKommentar.Top);
    AssertEquals('The text memo should retain its original width.',
      823, personTextFrame.dbmKommentar.Width);
    AssertEquals('The text memo should retain its original height.',
      577, personTextFrame.dbmKommentar.Height);
    AssertEquals('The text memo should retain its comment field binding.',
      'Kommentar', personTextFrame.dbmKommentar.DataField);
    AssertEquals('The text memo should retain its activation hint.',
      'Zeilenumbruch mit [Strg][Eingabetaste]',
      personTextFrame.dbmKommentar.Hint);
    AssertTrue('The memo exit event should belong to the frame.',
      personTextFrame.dbmKommentar.OnExit =
        @personTextFrame.dbmKommentarExit);
    AssertTrue(personTextFrame.dbmKommentar.DataSource =
      personTextFrame.dscKommentar);
    AssertTrue(personTextFrame.dbmKommentar.ReadOnly);
    AssertFalse('Tab enter should not dispatch through an inert adapter.',
      Assigned(tab.OnEnter));

    pageControl.Visible := True;
    mainForm.Show;
    pageControl.ActivePage := tab;
    Application.ProcessMessages;
    AssertTrue('The text memo must fit inside the production text frame.',
      personTextFrame.dbmKommentar.Left + personTextFrame.dbmKommentar.Width <=
        personTextFrame.ClientWidth);
    AssertTrue('The text memo must fit vertically inside the production frame.',
      personTextFrame.dbmKommentar.Top + personTextFrame.dbmKommentar.Height <=
        personTextFrame.ClientHeight);
    mainForm.Hide;
  finally
    mainForm.Free;
  end;
end;

procedure TTestAHW52PersonTextFrame.TestMemoExitRequestsInjectedAction;
var
  personTextFrame: TTextFrame;
  Probe: TTextAktionenProbe;
  Aktionen: ITextAktionen;
begin
  Application.Initialize;
  Probe := TTextAktionenProbe.Create;
  Aktionen := Probe;
  personTextFrame := TTextFrame.Create(nil);
  try
    personTextFrame.dbmKommentarExit(personTextFrame.dbmKommentar);
    personTextFrame.SetzeTextAktionen(Aktionen);
    personTextFrame.dbmKommentarExit(personTextFrame.dbmKommentar);
    AssertEquals(1, Probe.Count);
    personTextFrame.SetzeTextAktionen(nil);
    personTextFrame.dbmKommentarExit(personTextFrame.dbmKommentar);
    AssertEquals(1, Probe.Count);
  finally
    personTextFrame.Free;
  end;
end;

procedure TTestAHW52PersonTextFrame.TestReadOnlyHostSuppressesLegacySave;
var
  MainForm: TAHNHauptfenster;
  PageControl: TPageControl;
  Frame: TTextFrame;
  Memo: TMemo;
  Status: TLabel;
  Probe: TTextAktionenProbe;
  Aktionen: ITextAktionen;
begin
  Application.Initialize;
  Probe := TTextAktionenProbe.Create;
  Aktionen := Probe;
  MainForm := TAHNHauptfenster.Create(nil);
  try
    Frame := MainForm.FindComponent('TextFrame') as TTextFrame;
    PageControl := MainForm.FindComponent('pagWert1') as TPageControl;
    Frame.SetzeTextAktionen(Aktionen);
    PageControl.Visible := True;
    MainForm.Show;
    PageControl.ActivePage := Frame.Parent as TTabSheet;
    Application.ProcessMessages;
    MainForm.ActiveControl := Frame.dbmKommentar;
    AssertTrue(MainForm.ActiveControl = Frame.dbmKommentar);
    Frame.BindReadOnlySelection(nil, nil);
    Memo := Frame.FindComponent('ReadOnlyPersonText') as TMemo;
    AssertNotNull(Memo);
    AssertTrue(Memo.ReadOnly);
    AssertFalse('The compatibility memo must stay hidden.', Memo.Visible);
    AssertTrue('The production text memo must stay visible.',
      Frame.dbmKommentar.Visible);
    AssertTrue('The production text memo must remain focusable.',
      Frame.dbmKommentar.Enabled);
    AssertTrue('The production text memo must be read-only.',
      Frame.dbmKommentar.ReadOnly);
    AssertTrue('The production title label must stay visible.',
      Frame.lblTextTitel.Visible);
    Status := Frame.FindComponent('ReadOnlyPersonTextStatus') as TLabel;
    AssertEquals('Personentext nicht verfügbar.', Status.Caption);
    AssertFalse('The compatibility status panel must stay hidden.',
      Status.Parent.Visible);
    AssertTrue('The full status must fit in its top panel.',
      Status.Top + Status.Height <= Status.Parent.Height);
    Frame.dbmKommentarExit(Frame.dbmKommentar);
    AssertEquals(0, Probe.Count);
    MainForm.Hide;
  finally
    MainForm.Free;
  end;
end;

procedure TTestAHW52PersonTextFrame.TestDelphiTitlePriorityAndRawValues;
var
  Frame: TTextFrame;
begin
  AssertEquals('Text zu:  CARE Joe * 1971',
    TTextViewModel.Titel('CARE', 'Joe', '1971', '1972', '2020', '2021'));
  AssertEquals('Text zu:  CARE Joe ~ 1972',
    TTextViewModel.Titel('CARE', 'Joe', '   ', '1972', '2020', '2021'));
  AssertEquals('Text zu:  CARE Joe + 2020',
    TTextViewModel.Titel('CARE', 'Joe', '', '', '2020', '2021'));
  AssertEquals('Text zu:  CARE Joe # 2021',
    TTextViewModel.Titel('CARE', 'Joe', '', '', '', '2021'));
  AssertEquals('Text zu:  CARE Joe',
    TTextViewModel.Titel('CARE', 'Joe', '', '', '', ''));
  AssertEquals('Text zu:  CARE Joe *  1971 ',
    TTextViewModel.Titel('CARE', 'Joe', ' 1971 ', '', '', ''));
  Application.Initialize;
  Frame := TTextFrame.Create(nil);
  try
    Frame.ZeigeTitel('CARE', 'Joe', '', '1972', '2020', '2021');
    AssertEquals('Text zu:  CARE Joe ~ 1972', Frame.lblTextTitel.Caption);
  finally
    Frame.Free;
  end;
end;

procedure TTestAHW52PersonTextFrame.TestReadOnlyBindingDetachesLegacyDataSource;
var
  Frame: TTextFrame;
  Data: TBufDataset;
begin
  Application.Initialize;
  Frame := TTextFrame.Create(nil);
  Data := TAHW52BufDataset.Create(nil);
  try
    Frame.BindeDaten(Data);
    AssertTrue(Frame.dscKommentar.DataSet = Data);
    Frame.lblTextTitel.Visible := False;
    Frame.BindReadOnlySelection(nil, nil);
    AssertTrue(Frame.dscKommentar.DataSet = nil);
    Frame.BindeDaten(Data);
    AssertTrue(Frame.dscKommentar.DataSet = Data);
    AssertTrue(Frame.dbmKommentar.Visible);
    AssertTrue(Frame.dbmKommentar.Enabled);
    AssertTrue(Frame.lblTextTitel.Visible);
    AssertNull(Frame.FindComponent('ReadOnlyPersonText'));
    Frame.BindReadOnlySelection(nil, nil);
    AssertTrue(Frame.dscKommentar.DataSet = nil);
    AssertTrue(Frame.dbmKommentar.Visible);
    AssertTrue(Frame.dbmKommentar.ReadOnly);
    AssertTrue(Frame.lblTextTitel.Visible);
  finally
    Frame.Free;
    Data.Free;
  end;
end;

procedure TTestAHW52PersonTextFrame.TestEditableCommentPreservesVirtualFields;
const
  Original = '!GEDCOM UID: ABC-123'#13#10'!Titel: Dr.'#13#10'Alter Text';
var
  Host: TForm;
  Frame: TTextFrame;
  Data, Reopened: TBufDataset;
  Stream: TMemoryStream;
  Stored: string;
begin
  Application.Initialize;
  Host := TForm.Create(nil);
  Data := TAHW52BufDataset.Create(nil);
  Reopened := TAHW52BufDataset.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Frame := TTextFrame.Create(Host);
    Frame.Parent := Host;
    Frame.Align := alClient;
    Data.FieldDefs.Add('Kommentar', ftMemo);
    Frame.BindeDaten(Data);
    AssertTrue(Frame.dbmKommentar.ReadOnly);
    Data.CreateDataset;
    Data.Append;
    Data.FieldByName('Kommentar').AsString := Original;
    Data.Post;
    AssertFalse(Frame.dbmKommentar.ReadOnly);
    Host.Show;
    Application.ProcessMessages;
    AssertEquals('Alter Text', Trim(Frame.dbmKommentar.Text));
    Data.Edit;
    Data.Post;
    AssertEquals('Loading the editor must not change the stored comment.',
      Original, Data.FieldByName('Kommentar').AsString);
    Frame.dbmKommentar.SetFocus;
    Data.Edit;
    Frame.dbmKommentar.Text := 'Neuer Text' + LineEnding + '!Sichtbare Zeile';
    Data.Post;
    Stored := Data.FieldByName('Kommentar').AsString;
    AssertTrue(Pos('!GEDCOM UID: ABC-123', Stored) > 0);
    AssertTrue(Pos('!Titel: Dr.', Stored) > 0);
    AssertTrue(Pos('\!Sichtbare Zeile', Stored) > 0);
    AssertEquals('Neuer Text' + LineEnding + '!Sichtbare Zeile',
      SichtbarerKommentar(Stored));
    Data.Edit;
    Data.FieldByName('Kommentar').AsString := 'Verworfen';
    Data.Cancel;
    AssertEquals(Stored, Data.FieldByName('Kommentar').AsString);
    Data.SaveToStream(Stream);
    Stream.Position := 0;
    Reopened.LoadFromStream(Stream);
    AssertEquals(Stored, Reopened.FieldByName('Kommentar').AsString);
    Data.ReadOnly := True;
    Frame.BindeDaten(Data);
    AssertTrue(Frame.dbmKommentar.ReadOnly);
    AssertEquals(Stored, Data.FieldByName('Kommentar').AsString);
    Data.ReadOnly := False;
    Frame.BindeDaten(Data);
    AssertFalse(Frame.dbmKommentar.ReadOnly);
    Frame.BindReadOnlySelection(nil, nil);
    Frame.BindeDaten(Data);
    Frame.dbmKommentar.SetFocus;
    Data.Edit;
    Frame.dbmKommentar.Text := 'Nach dem Wechsel';
    Data.Post;
    Stored := Data.FieldByName('Kommentar').AsString;
    AssertTrue(Pos('!GEDCOM UID: ABC-123', Stored) > 0);
    AssertTrue(Pos('!Titel: Dr.', Stored) > 0);
    AssertEquals('Nach dem Wechsel', SichtbarerKommentar(Stored));
    Data.Close;
    AssertTrue(Frame.dbmKommentar.ReadOnly);
    Host.Hide;
  finally
    Host.Free;
    Stream.Free;
    Reopened.Free;
    Data.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52PersonTextFrame);

end.
