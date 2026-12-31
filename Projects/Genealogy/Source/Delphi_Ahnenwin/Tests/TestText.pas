unit TestText;

interface

uses
  TestFramework, Classes, Forms, StdCtrls, DBCtrls, DB, DBClient, AHNText, AHNTextVM,
  AHNTextAktionen, AHNVirtuelleFelder;

type
  TTextTests = class(TTestCase)
  private
    FFrame: TTextFrame;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndControls;
    procedure TestTitelPrioritaet;
    procedure TestTitelTrimUndRohwert;
    procedure TestZeigeTitel;
    procedure TestFokussiereKommentar;
    procedure TestKommentarExit;
    procedure TestKommentarEditorVerstecktUndErhaeltVirtuelleZeilen;
  end;

implementation

type
  TTextAktionenProbe = class(TInterfacedObject, ITextAktionen)
  public
    Anzahl: Integer;
    procedure KommentarVerlassen;
  end;

procedure TTextAktionenProbe.KommentarVerlassen;
begin
  Inc(Anzahl);
end;

procedure TTextTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FFrame := TTextFrame.Create(nil);
end;

procedure TTextTests.TearDown;
begin
  FFrame.Free;
  inherited TearDown;
end;

procedure TTextTests.TestFrameDfmUndControls;
begin
  CheckEquals(3, FFrame.ComponentCount, 'Zwei Controls und die lokale DataSource');
  Check(FFrame.FindComponent('dbmKommentar') is TDBMemo);
  Check(FFrame.FindComponent('lblTextTitel') is TLabel);
  CheckNull(FFrame.FindComponent('DBMemo1'));
  CheckNull(FFrame.FindComponent('Label21'));
  CheckEquals('Zeilenumbruch mit [Eingabetaste]', FFrame.dbmKommentar.Hint);
  Check(FFrame.dbmKommentar.ScrollBars = ssVertical);
  Check(FFrame.dbmKommentar.WantReturns, 'Enter erzeugt Zeilenumbruch im Memo');
  Check(FFrame.dbmKommentar.WantTabs);
  CheckEquals(0, FFrame.dbmKommentar.TabOrder);
  CheckEquals(617, FFrame.dbmKommentar.Width);
  CheckEquals(433, FFrame.dbmKommentar.Height);
  Check(Assigned(FFrame.dbmKommentar.OnExit));
  Check(TMethod(FFrame.dbmKommentar.OnExit).Data = FFrame);
  Check(FFrame.dbmKommentar.DataSource = FFrame.dscKommentar);
  Check(FFrame.dscKommentar.Owner = FFrame);
  CheckNull(FFrame.dscKommentar.DataSet, 'Kein externes Dataset im DFM');
  CheckEquals('Kommentar', FFrame.dbmKommentar.DataField);
end;

procedure TTextTests.TestTitelPrioritaet;
begin
  CheckEquals('Text zu:  CARE Joe * 1971',
    TTextViewModel.Titel('CARE', 'Joe', '1971', '1972', '2020', '2021'));
  CheckEquals('Text zu:  CARE Joe ~ 1972',
    TTextViewModel.Titel('CARE', 'Joe', '', '1972', '2020', '2021'));
  CheckEquals('Text zu:  CARE Joe + 2020',
    TTextViewModel.Titel('CARE', 'Joe', '', '', '2020', '2021'));
  CheckEquals('Text zu:  CARE Joe # 2021',
    TTextViewModel.Titel('CARE', 'Joe', '', '', '', '2021'));
  CheckEquals('Text zu:  CARE Joe', TTextViewModel.Titel('CARE', 'Joe', '', '', '', ''));
end;

procedure TTextTests.TestTitelTrimUndRohwert;
begin
  CheckEquals('Text zu:  CARE Joe ~ 1972',
    TTextViewModel.Titel('CARE', 'Joe', '   ', '1972', '', ''));
  CheckEquals('Text zu:  CARE Joe *  1971 ',
    TTextViewModel.Titel('CARE', 'Joe', ' 1971 ', '', '', ''));
end;

procedure TTextTests.TestZeigeTitel;
begin
  FFrame.ZeigeTitel('CARE', 'Joe', '', '1972', '2020', '2021');
  CheckEquals('Text zu:  CARE Joe ~ 1972', FFrame.lblTextTitel.Caption);
end;

procedure TTextTests.TestFokussiereKommentar;
var
  Host: TForm;
begin
  Host := TForm.Create(nil);
  try
    FFrame.Parent := Host;
    Host.Show;
    try
      FFrame.FokussiereKommentar;
      Check(Host.ActiveControl = FFrame.dbmKommentar,
        'Memo erhaelt beim Tab-Eintritt sofort den Fokus');
    finally
      Host.Hide;
    end;
  finally
    FFrame.Parent := nil;
    Host.Free;
  end;
end;

procedure TTextTests.TestKommentarExit;
var
  probe: TTextAktionenProbe;
  aktionen: ITextAktionen;
begin
  FFrame.dbmKommentar.OnExit(FFrame.dbmKommentar); { ohne Host }
  probe := TTextAktionenProbe.Create;
  aktionen := probe;
  FFrame.SetzeTextAktionen(aktionen);
  FFrame.dbmKommentar.OnExit(FFrame.dbmKommentar);
  CheckEquals(1, probe.Anzahl, 'Genau ein fachlicher Aufruf');
  FFrame.SetzeTextAktionen(nil);
  FFrame.dbmKommentar.OnExit(FFrame.dbmKommentar);
  CheckEquals(1, probe.Anzahl, 'Nach Trennung kein weiterer Aufruf');
end;

procedure TTextTests.TestKommentarEditorVerstecktUndErhaeltVirtuelleZeilen;
var
  Daten: TClientDataSet;
  Host: TForm;
  Gespeichert, Virtuell, Sichtbar: string;
begin
  Daten := TClientDataSet.Create(nil);
  Host := TForm.Create(nil);
  try
    FFrame.Parent := Host;
    Host.Handle;
    Daten.FieldDefs.Add('Kommentar', ftMemo, 0);
    Daten.CreateDataSet;
    Daten.Append;
    Daten.FieldByName('Kommentar').AsString :=
      '!GEDCOM UID: abc'#13#10'!GEDCOM TITL: Sir'#13#10'Alter Text';
    Daten.Post;
    FFrame.BindeDaten(Daten);
    CheckEquals('Alter Text', FFrame.dbmKommentar.Lines.Text);

    Daten.Edit;
    FFrame.dbmKommentar.Lines.Text := 'Neuer Text';
    Daten.Post;
    Gespeichert := Daten.FieldByName('Kommentar').AsString;
    TrenneKommentar(Gespeichert, Virtuell, Sichtbar);
    Check(Pos('!GEDCOM UID: abc', Virtuell) > 0);
    Check(Pos('!GEDCOM TITL: Sir', Virtuell) > 0);
    CheckEquals('Neuer Text', Sichtbar);
  finally
    FFrame.BindeDaten(nil);
    FFrame.Parent := nil;
    Host.Free;
    Daten.Free;
  end;
end;

initialization
  RegisterTest(TTextTests.Suite);
end.
