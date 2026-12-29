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
  Classes, SysUtils, DB, Forms, StdCtrls, BufDataset, frmAhnenWinMain, AHNTextVM,
  AHNVirtuelleFelder, AHW52BufDataset;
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
  mainForm: TForm1;
begin
  Application.Initialize;
  mainForm := TForm1.Create(nil);
  try
    AssertTrue('TabSheet6 should stream its production person-text frame.',
      Assigned(mainForm.PersonTextFrame));
    AssertTrue('The person-text frame should be parented by TabSheet6.',
      mainForm.PersonTextFrame.Parent = mainForm.TabSheet6);
    AssertEquals('The text tab caption should remain unchanged.',
      'Text', mainForm.TabSheet6.Caption);
    AssertEquals('The text tab image index should remain unchanged.',
      5, mainForm.TabSheet6.ImageIndex);
    AssertEquals('The frame should own two controls and a local data source.',
      3, mainForm.PersonTextFrame.ComponentCount);
    AssertEquals('The text label should retain its original horizontal position.',
      64, mainForm.PersonTextFrame.lblTextTitel.Left);
    AssertEquals('The text memo should retain its original horizontal position.',
      64, mainForm.PersonTextFrame.dbmKommentar.Left);
    AssertEquals('The text memo should retain its original vertical position.',
      53, mainForm.PersonTextFrame.dbmKommentar.Top);
    AssertEquals('The text memo should retain its original width.',
      823, mainForm.PersonTextFrame.dbmKommentar.Width);
    AssertEquals('The text memo should retain its original height.',
      577, mainForm.PersonTextFrame.dbmKommentar.Height);
    AssertEquals('The text memo should retain its comment field binding.',
      'Kommentar', mainForm.PersonTextFrame.dbmKommentar.DataField);
    AssertEquals('The text memo should retain its activation hint.',
      'Zeilenumbruch mit [Strg][Eingabetaste]',
      mainForm.PersonTextFrame.dbmKommentar.Hint);
    AssertTrue('The memo exit event should belong to the frame.',
      mainForm.PersonTextFrame.dbmKommentar.OnExit =
        @mainForm.PersonTextFrame.dbmKommentarExit);
    AssertTrue(mainForm.PersonTextFrame.dbmKommentar.DataSource =
      mainForm.PersonTextFrame.dscKommentar);
    AssertTrue(mainForm.PersonTextFrame.dbmKommentar.ReadOnly);
    AssertFalse('Tab enter should not dispatch through an inert adapter.',
      Assigned(mainForm.TabSheet6.OnEnter));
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
  MainForm: TForm1;
  Frame: TTextFrame;
  Memo: TMemo;
  Status: TLabel;
  Probe: TTextAktionenProbe;
  Aktionen: ITextAktionen;
begin
  Application.Initialize;
  Probe := TTextAktionenProbe.Create;
  Aktionen := Probe;
  MainForm := TForm1.Create(nil);
  try
    Frame := MainForm.PersonTextFrame;
    Frame.SetzeTextAktionen(Aktionen);
    MainForm.OnActivate := nil;
    MainForm.Show;
    MainForm.PageControl1.ActivePage := MainForm.TabSheet6;
    Application.ProcessMessages;
    MainForm.ActiveControl := Frame.dbmKommentar;
    AssertTrue(MainForm.ActiveControl = Frame.dbmKommentar);
    Frame.BindReadOnlySelection(nil, nil);
    Memo := Frame.FindComponent('ReadOnlyPersonText') as TMemo;
    AssertNotNull(Memo);
    AssertTrue(Memo.ReadOnly);
    AssertTrue(Memo.Visible);
    AssertFalse(Frame.dbmKommentar.Visible);
    AssertFalse(Frame.dbmKommentar.Enabled);
    AssertFalse(Frame.lblTextTitel.Visible);
    Status := Frame.FindComponent('ReadOnlyPersonTextStatus') as TLabel;
    AssertEquals('Personentext nicht verfügbar.', Status.Caption);
    AssertTrue('The full status must fit in its top panel.',
      Status.Top + Status.Height <= Status.Parent.Height);
    AssertTrue('The text memo must not cover the status panel.',
      Memo.Top >= Status.Parent.Top + Status.Parent.Height);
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
    AssertFalse(Frame.lblTextTitel.Visible);
    AssertNull(Frame.FindComponent('ReadOnlyPersonText'));
    Frame.BindReadOnlySelection(nil, nil);
    AssertTrue(Frame.dscKommentar.DataSet = nil);
    AssertFalse(Frame.dbmKommentar.Visible);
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
