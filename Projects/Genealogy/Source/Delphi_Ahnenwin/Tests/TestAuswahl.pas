unit TestAuswahl;

{ Frame-Gates der bewussten Inline-Auswahl: echtes DFM, lokale DataSource,
  unveraenderte Captions/Geometrie und senderloser Fachvertrag. }

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls,
  Windows, Graphics, Grids, DBGrids, DB, DBTables, DBClient, AHNAuswahl,
  AHNAuswahlAktionen, AHNTextHint;

type
  TAuswahlTests = class(TTestCase)
  private
    FFrame: TAuswahlFrame;
    FHost: TForm;
    FSuchRufe: Integer;
    FSuchAuftrag: TAuswahlSuchauftrag;
    FBuchstabenRufe: Integer;
    FBuchstabe: Word;
    FEscapeRufe: Integer;
    FNummerRufe: Integer;
    FNummer: Integer;
    FGridWarBeimSuchenGetrennt: Boolean;
    procedure PersonSuchen(const AAuftrag: TAuswahlSuchauftrag);
    procedure PersonOeffnen(ANummer: Integer);
    procedure BuchstabeSuchen(AKey: Word);
    procedure Schliessen;
    procedure QuelldatenNachScroll(DataSet: TDataSet);
    function CueBannerSichtbar(AEdit: TTextHintEdit): Boolean;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestFrameDfmUndPanel;
    procedure TestOriginalCaptions;
    procedure TestEingabehinweiseSindKeineFeldwerte;
    procedure TestGridSpaltenUndPosition;
    procedure TestGridStretchesWithFrame;
    procedure TestSuchauftragZumInterface;
    procedure TestEscapeZumInterface;
    procedure TestGridaktionenZumInterface;
    procedure TestAktivierungLeertFelder;
    procedure TestSuchfeldExitLaesstFilterFokus;
    procedure TestLokaleDatenquelle;
    procedure TestEnterLoestNamenssucheAus;
    procedure TestTop500DisabledOnlyForSmallResult;
    procedure TestSchnellfilterFindetNameVornameUndAKA;
    procedure TestTop500BegrenztFilterUndCheckboxErweitert;
    procedure TestGridHeaderSortiertNachSpalte;
  end;

implementation

type
  TAuswahlAktionenProbe = class(TInterfacedObject, IAuswahlAktionen)
  private
    FOwner: TAuswahlTests;
  public
    constructor Create(AOwner: TAuswahlTests);
    procedure PersonSuchen(const AAuftrag: TAuswahlSuchauftrag);
    procedure PersonOeffnen(ANummer: Integer);
    procedure BuchstabeSuchen(AKey: Word);
    procedure Schliessen;
  end;

constructor TAuswahlAktionenProbe.Create(AOwner: TAuswahlTests);
begin
  inherited Create;
  FOwner := AOwner;
end;

procedure TAuswahlAktionenProbe.PersonSuchen(
  const AAuftrag: TAuswahlSuchauftrag);
begin
  FOwner.PersonSuchen(AAuftrag);
end;

procedure TAuswahlAktionenProbe.PersonOeffnen(ANummer: Integer);
begin
  FOwner.PersonOeffnen(ANummer);
end;

procedure TAuswahlAktionenProbe.BuchstabeSuchen(AKey: Word);
begin
  FOwner.BuchstabeSuchen(AKey);
end;

procedure TAuswahlAktionenProbe.Schliessen;
begin
  FOwner.Schliessen;
end;

procedure TAuswahlTests.PersonSuchen(
  const AAuftrag: TAuswahlSuchauftrag);
begin
  Inc(FSuchRufe);
  FSuchAuftrag := AAuftrag;
end;

procedure TAuswahlTests.PersonOeffnen(ANummer: Integer);
begin
  Inc(FNummerRufe);
  FNummer := ANummer;
end;

procedure TAuswahlTests.BuchstabeSuchen(AKey: Word);
begin
  Inc(FBuchstabenRufe);
  FBuchstabe := AKey;
end;

procedure TAuswahlTests.Schliessen;
begin
  Inc(FEscapeRufe);
end;

procedure TAuswahlTests.QuelldatenNachScroll(DataSet: TDataSet);
begin
  if FFrame.dbgPersonen.DataSource = nil then
    FGridWarBeimSuchenGetrennt := True;
end;

procedure TAuswahlTests.SetUp;
begin
  inherited SetUp;
  Application.Initialize;
  FHost := nil;
  FFrame := TAuswahlFrame.Create(nil);
  FSuchRufe := 0;
  FBuchstabenRufe := 0;
  FEscapeRufe := 0;
  FNummerRufe := 0;
  FGridWarBeimSuchenGetrennt := False;
end;

procedure TAuswahlTests.TearDown;
begin
  FFrame.Free;
  FFrame := nil;
  FHost.Free;
  FHost := nil;
  inherited TearDown;
end;

procedure TAuswahlTests.TestFrameDfmUndPanel;
begin
  CheckEquals(12, FFrame.ComponentCount,
    'Elf Controls und eine lokale Quelle');
  Check(FFrame.FindComponent('panFilter') is TPanel, 'panFilter ist ein TPanel');
  CheckEquals(68, FFrame.panFilter.Height, 'Panel enthaelt zwei Filterzeilen');
  CheckEquals('', FFrame.panFilter.Caption, 'Panel-Caption ist leer');
  Check(FFrame.FindComponent('edtNameOderNummer') is TEdit);
  Check(FFrame.FindComponent('edtVornamen') is TEdit);
  Check(FFrame.edtNameOderNummer is TTextHintEdit);
  Check(FFrame.edtVornamen is TTextHintEdit);
  Check(FFrame.FindComponent('btnSuchen') is TButton);
  Check(FFrame.FindComponent('edtSchnellfilter') is TTextHintEdit);
  Check(FFrame.FindComponent('chkTop500') is TCheckBox);
  Check(FFrame.chkTop500.Checked, 'Top 500 ist standardmaessig aktiv');
  Check(FFrame.FindComponent('dbgPersonen') is TDBGrid);
  Check(FFrame.FindComponent('dscAuswahl') is TDataSource);
  Check(Assigned(FFrame.btnSuchen.OnClick));
  Check(Assigned(FFrame.dbgPersonen.OnDblClick));
  Check(FFrame.dbgPersonen.DataSource = FFrame.dscAuswahl);
  CheckEquals(10, FFrame.dbgPersonen.Columns.Count);
end;

procedure TAuswahlTests.TestOriginalCaptions;
begin
  CheckEquals('Name / Nr.', FFrame.lblNameOder.Caption);
  CheckEquals('Datensatz-Nr.', FFrame.lblDatensatzNr.Caption);
  CheckEquals('Vornamen', FFrame.lblVornamen.Caption);
  CheckEquals('Filter', FFrame.lblSchnellfilter.Caption);
  CheckEquals('suchen', FFrame.btnSuchen.Caption);
end;

procedure TAuswahlTests.TestEingabehinweiseSindKeineFeldwerte;
begin
  CheckEquals('Name oder Nummer eingeben',
    FFrame.edtNameOderNummer.TextHint,
    'Suchhinweis ist als Platzhalter konfiguriert');
  CheckEquals('', FFrame.edtNameOderNummer.Text,
    'Hinweis wird nicht zum Suchwert');

  CheckEquals('Vorname (optional)', FFrame.edtVornamen.TextHint,
    'Vorname hat einen optionalen Platzhalter');
  CheckEquals('', FFrame.edtVornamen.Text,
    'Hinweis wird nicht zum Vornamenwert');
  CheckEquals('Name, Vorname oder AKA filtern',
    FFrame.edtSchnellfilter.TextHint);

  FHost := TForm.Create(nil);
  FHost.Width := 800;
  FHost.Height := 100;
  FFrame.Parent := FHost;
  FFrame.Align := alTop;
  FHost.Show;
  FFrame.edtNameOderNummer.SetFocus;
  UpdateWindow(FFrame.edtNameOderNummer.Handle);
  Check(CueBannerSichtbar(FFrame.edtNameOderNummer),
    'Platzhalter wird blass im leeren Suchfeld gezeichnet');

  FFrame.edtNameOderNummer.Text := 'Muster';
  FFrame.edtNameOderNummer.Invalidate;
  UpdateWindow(FFrame.edtNameOderNummer.Handle);
  CheckEquals('Muster', FFrame.edtNameOderNummer.Text,
    'Eingabe bleibt normaler Feldinhalt');
  Check(not CueBannerSichtbar(FFrame.edtNameOderNummer),
    'Platzhalter verschwindet bei Eingabe');
  FFrame.edtNameOderNummer.Text := '';
  FFrame.edtNameOderNummer.Invalidate;
  UpdateWindow(FFrame.edtNameOderNummer.Handle);
  CheckEquals('', FFrame.edtNameOderNummer.Text,
    'Leeren laesst das Eingabefeld leer');
  Check(CueBannerSichtbar(FFrame.edtNameOderNummer),
    'Platzhalter erscheint nach dem Leeren erneut');
end;

function TAuswahlTests.CueBannerSichtbar(AEdit: TTextHintEdit): Boolean;
var
  X, Y, Unterschiede: Integer;
  R: TRect;
  Hinweisbild, Leerbild: TBitmap;
  TextHint: string;

  procedure BildErfassen(ABild: TBitmap);
  var
    DC: HDC;
  begin
    UpdateWindow(AEdit.Handle);
    ABild.Width := R.Right;
    ABild.Height := R.Bottom;
    DC := GetDC(AEdit.Handle);
    if DC = 0 then RaiseLastOSError;
    try
      if not BitBlt(ABild.Canvas.Handle, 0, 0, R.Right, R.Bottom,
        DC, 0, 0, SRCCOPY) then RaiseLastOSError;
    finally
      ReleaseDC(AEdit.Handle, DC);
    end;
  end;

begin
  Result := False;
  Windows.GetClientRect(AEdit.Handle, R);
  TextHint := AEdit.TextHint;
  Hinweisbild := TBitmap.Create;
  Leerbild := nil;
  HideCaret(AEdit.Handle);
  try
    Leerbild := TBitmap.Create;
    BildErfassen(Hinweisbild);
    AEdit.TextHint := '';
    BildErfassen(Leerbild);
    Unterschiede := 0;
    for Y := 0 to R.Bottom - 1 do
      for X := 0 to R.Right - 1 do
        if Hinweisbild.Canvas.Pixels[X, Y] <> Leerbild.Canvas.Pixels[X, Y] then
        begin
          Inc(Unterschiede);
          if Unterschiede >= 4 then
          begin
            Result := True;
            Exit;
          end;
        end;
  finally
    AEdit.TextHint := TextHint;
    UpdateWindow(AEdit.Handle);
    ShowCaret(AEdit.Handle);
    Leerbild.Free;
    Hinweisbild.Free;
  end;
end;

procedure TAuswahlTests.TestGridSpaltenUndPosition;
begin
  CheckEquals(72, FFrame.dbgPersonen.Top);
  CheckEquals(418, FFrame.dbgPersonen.Height);
  CheckEquals(740, FFrame.dbgPersonen.Width);
  CheckEquals(10, FFrame.dbgPersonen.Columns.Count);
  CheckEquals('Nummer', FFrame.dbgPersonen.Columns[0].FieldName);
  CheckEquals('Namex', FFrame.dbgPersonen.Columns[3].FieldName);
  CheckEquals('*', FFrame.dbgPersonen.Columns[4].Title.Caption);
  CheckEquals('~', FFrame.dbgPersonen.Columns[6].Title.Caption);
  CheckEquals('+', FFrame.dbgPersonen.Columns[8].Title.Caption);
end;

procedure TAuswahlTests.TestGridStretchesWithFrame;
begin
  FHost := TForm.Create(nil);
  FHost.ClientWidth := 1200;
  FHost.ClientHeight := 700;
  FFrame.Parent := FHost;
  FFrame.Align := alClient;
  FHost.Show;
  Application.ProcessMessages;
  CheckEquals(FHost.ClientWidth - 52, FFrame.dbgPersonen.Width);
  CheckEquals(FHost.ClientHeight - 82, FFrame.dbgPersonen.Height);
end;

procedure TAuswahlTests.TestSuchauftragZumInterface;
var
  aktionen: IAuswahlAktionen;
begin
  aktionen := TAuswahlAktionenProbe.Create(Self);
  FFrame.SetzeAuswahlAktionen(aktionen);
  FFrame.edtNameOderNummer.Text := '23';
  FFrame.edtVornamen.Text := 'Joe';
  FFrame.btnSuchenClick(FFrame);
  CheckEquals(1, FSuchRufe, 'Ein senderloser Suchauftrag');
  Check(FSuchAuftrag.Art = asaNummer, 'Zahlenregel bleibt erhalten');
  CheckEquals(23, FSuchAuftrag.Nummer);
  Check(not FSuchAuftrag.SetzeNummer);
end;

procedure TAuswahlTests.TestEscapeZumInterface;
var
  aktionen: IAuswahlAktionen;
  key: Word;
begin
  aktionen := TAuswahlAktionenProbe.Create(Self);
  FFrame.SetzeAuswahlAktionen(aktionen);
  key := 27;
  FFrame.edtNameOderNummerKeyDown(FFrame.edtNameOderNummer, key, []);
  CheckEquals(1, FEscapeRufe, 'Escape wird senderlos an den Host gemeldet');
end;

procedure TAuswahlTests.TestGridaktionenZumInterface;
var
  aktionen: IAuswahlAktionen;
  dataset: TClientDataSet;
  key: Word;
begin
  aktionen := TAuswahlAktionenProbe.Create(Self);
  FFrame.SetzeAuswahlAktionen(aktionen);
  dataset := TClientDataSet.Create(nil);
  try
    dataset.FieldDefs.Add('Nummer', ftInteger, 0, False);
    dataset.FieldDefs.Add('Name', ftString, 20, False);
    dataset.CreateDataSet;
    dataset.AppendRecord([42, 'Care']);
    FFrame.BindeDaten(dataset);
    FFrame.AuswahlAktivieren;
    FFrame.dbgPersonen.Columns[0].FieldName := 'Name';
    FFrame.GridDblClick(FFrame.dbgPersonen);
    CheckEquals(1, FNummerRufe, 'Doppelklick ruft den Fachvertrag');
    CheckEquals(42, FNummer, 'Doppelklick uebergibt die Dataset-Nummer');
    key := Ord('C');
    FFrame.GridKeyDown(FFrame.dbgPersonen, key, []);
    CheckEquals(1, FBuchstabenRufe, 'Buchstabennavigation ruft den Fachvertrag');
    CheckEquals(Ord('C'), FBuchstabe);
    key := 13;
    FFrame.GridKeyDown(FFrame.dbgPersonen, key, []);
    CheckEquals(2, FNummerRufe, 'Enter uebernimmt dieselbe Grid-Nummer');
  finally
    FFrame.dbgPersonen.Columns[0].FieldName := 'Nummer';
    FFrame.BindeDaten(nil);
    dataset.Free;
  end;
end;

procedure TAuswahlTests.TestAktivierungLeertFelder;
begin
  FFrame.edtNameOderNummer.Text := 'Care';
  FFrame.edtVornamen.Text := 'Joe';
  FFrame.AuswahlAktivieren;
  CheckEquals('', FFrame.edtNameOderNummer.Text);
  CheckEquals('', FFrame.edtVornamen.Text);
end;

procedure TAuswahlTests.TestSuchfeldExitLaesstFilterFokus;
begin
  FHost := TForm.Create(nil);
  FHost.ClientWidth := 800;
  FHost.ClientHeight := 600;
  FFrame.Parent := FHost;
  FFrame.Align := alClient;
  FHost.Show;
  Application.ProcessMessages;
  FFrame.edtSchnellfilter.SetFocus;
  Check(GetFocus = FFrame.edtSchnellfilter.Handle,
    'Der Filter hat vor dem Suchfeld-Exit den Fokus');
  FFrame.edtNameOderNummerExit(FFrame.edtNameOderNummer);
  Check(GetFocus = FFrame.edtSchnellfilter.Handle,
    'Das Verlassen des Namensfeldes klaut dem Filter nicht den Fokus');
  FFrame.edtVornamenExit(FFrame.edtVornamen);
  Check(GetFocus = FFrame.edtSchnellfilter.Handle,
    'Das Verlassen des Vornamenfeldes klaut dem Filter nicht den Fokus');
end;

procedure TAuswahlTests.TestLokaleDatenquelle;
var
  dataset: TTable;
begin
  dataset := TTable.Create(nil);
  try
    FFrame.BindeDaten(dataset);
    Check(FFrame.dscAuswahl.DataSet = dataset,
      'Ohne Schnellfilter bleibt die BDE-Quelle direkt gebunden');
  finally
    FFrame.BindeDaten(nil);
    dataset.Free;
  end;
end;

procedure TAuswahlTests.TestEnterLoestNamenssucheAus;
var
  aktionen: IAuswahlAktionen;
  key: Char;
begin
  aktionen := TAuswahlAktionenProbe.Create(Self);
  FFrame.SetzeAuswahlAktionen(aktionen);
  FFrame.edtNameOderNummer.Text := 'Muller';
  FFrame.edtVornamen.Text := 'Joe';
  key := #13;
  FFrame.edtNameOderNummerKeyPress(FFrame.edtNameOderNummer, key);
  CheckEquals(#0, key);
  CheckEquals(1, FSuchRufe);
  Check(FSuchAuftrag.Art = asaName);
  CheckEquals('Muller', FSuchAuftrag.Name);
  CheckEquals('Joe', FSuchAuftrag.Vorname);
end;

procedure TAuswahlTests.TestTop500DisabledOnlyForSmallResult;
var
  dataset: TClientDataSet;
  I: Integer;
begin
  dataset := TClientDataSet.Create(nil);
  try
    dataset.FieldDefs.Add('Nummer', ftInteger);
    dataset.FieldDefs.Add('Name', ftString, 40);
    dataset.FieldDefs.Add('Vornamen', ftString, 40);
    dataset.FieldDefs.Add('Namex', ftString, 60);
    dataset.CreateDataSet;
    for I := 1 to 701 do
      if I <= 100 then
        dataset.AppendRecord([I, 'Other' + IntToStr(I), 'Vorname', ''])
      else if I <= 700 then
        dataset.AppendRecord([I, 'Muller' + IntToStr(I), 'Vorname', ''])
      else
        dataset.AppendRecord([I, 'RareMatch', 'Vorname', '']);
    FFrame.BindeDaten(dataset);
    FFrame.AuswahlAktivieren;
    FFrame.chkTop500.Checked := False;
    FFrame.edtSchnellfilter.Text := 'rare';
    FFrame.edtSchnellfilterChange(FFrame.edtSchnellfilter);
    Check(FFrame.chkTop500.Enabled,
      'Ungewaehltes Top 500 bleibt bei weniger als 500 Treffern verfuegbar');
    Check(not FFrame.chkTop500.Checked);

    FFrame.chkTop500.Checked := True;
    FFrame.chkTop500Click(FFrame.chkTop500);
    Check(FFrame.chkTop500.Checked,
      'Die wegen weniger Treffern deaktivierte Checkbox bleibt angewaehlt');
    Check(not FFrame.chkTop500.Enabled,
      'Angewaehltes Top 500 wird bei weniger als 500 Treffern deaktiviert');

    FFrame.edtSchnellfilter.Text := 'mull';
    FFrame.edtSchnellfilterChange(FFrame.edtSchnellfilter);
    CheckEquals(500, FFrame.dscAuswahl.DataSet.RecordCount,
      'Die neue Suche erreicht die 500-Treffer-Grenze');
    Check(FFrame.chkTop500.Enabled,
      'Bei 500 Treffern wird Top 500 wieder verfuegbar');
  finally
    FFrame.BindeDaten(nil);
    dataset.Free;
  end;
end;

procedure TAuswahlTests.TestSchnellfilterFindetNameVornameUndAKA;
var
  dataset: TClientDataSet;
  raster: TClientDataSet;
begin
  dataset := TClientDataSet.Create(nil);
  try
    dataset.FieldDefs.Add('Nummer', ftInteger);
    dataset.FieldDefs.Add('Name', ftString, 40);
    dataset.FieldDefs.Add('Vornamen', ftString, 40);
    dataset.FieldDefs.Add('Namex', ftString, 60);
    dataset.CreateDataSet;
    dataset.AppendRecord([1, 'MullerName', 'Anna', '']);
    dataset.AppendRecord([2, 'Anders', 'MullerVorname', '']);
    dataset.AppendRecord([3, 'Alias', 'Berta', 'MullerAKA verh. Nachname']);
    dataset.AppendRecord([4, 'Anders', 'Klara', 'FremdAKA verh. Muller']);
    FFrame.BindeDaten(dataset);
    FFrame.AuswahlAktivieren;
    Check(FFrame.dscAuswahl.DataSet = dataset,
      'Leerer Schnellfilter laesst die gemeinsame Quelle gebunden');
    Check(FFrame.chkTop500.Enabled,
      'Ohne Filterergebnis bleibt Top 500 verfuegbar');
    dataset.AfterScroll := QuelldatenNachScroll;
    FFrame.edtSchnellfilter.Text := 'mull';
    FFrame.edtSchnellfilterChange(FFrame.edtSchnellfilter);
    raster := FFrame.dscAuswahl.DataSet as TClientDataSet;
    Check(raster <> dataset, 'Schnellfilter arbeitet in einem lokalen Snapshot');
    Check(FGridWarBeimSuchenGetrennt,
      'DBGrid ist waehrend der Quellensuche von der DataSource getrennt');
    Check(FFrame.dbgPersonen.DataSource = FFrame.dscAuswahl,
      'DBGrid wird nach der Quellensuche wieder verbunden');
    CheckEquals(3, raster.RecordCount,
      'Name, Vorname und AKA werden durchsucht, nicht der Familienname-Anteil');
    Check(not FFrame.chkTop500.Enabled,
      'Top 500 wird bei weniger als 500 Ergebnistreffern deaktiviert');
    Check(FFrame.chkTop500.Checked,
      'Bei deaktivierter Ergebnisgrenze bleibt die Checkbox angewaehlt');
    CheckEquals(1, raster.FieldByName('Nummer').AsInteger);
    Check(raster.Locate('Nummer', 2, []), 'Vorname trifft den Filter');
    Check(raster.Locate('Nummer', 3, []), 'AKA trifft den Filter');
    Check(not raster.Locate('Nummer', 4, []),
      'Der Familienname-Anteil ist kein AKA-Treffer');
    FFrame.edtSchnellfilter.Text := 'mull   anna';
    FFrame.edtSchnellfilterChange(FFrame.edtSchnellfilter);
    raster := FFrame.dscAuswahl.DataSet as TClientDataSet;
    CheckEquals(1, raster.RecordCount,
      'Leerzeichen verknuepfen alle Filterbegriffe mit UND');
    CheckEquals(1, raster.FieldByName('Nummer').AsInteger,
      'Begriffe duerfen in unterschiedlichen Namensfeldern stehen');
    FFrame.edtSchnellfilter.Text := 'mull berta';
    FFrame.edtSchnellfilterChange(FFrame.edtSchnellfilter);
    raster := FFrame.dscAuswahl.DataSet as TClientDataSet;
    CheckEquals(1, raster.RecordCount,
      'AKA und Vorname koennen gemeinsam alle Begriffe erfuellen');
    CheckEquals(3, raster.FieldByName('Nummer').AsInteger);
    FFrame.GridTitleClick(FFrame.dbgPersonen.Columns[1]);
    FFrame.edtSchnellfilter.Text := '';
    FFrame.edtSchnellfilterChange(FFrame.edtSchnellfilter);
    Check(FFrame.dscAuswahl.DataSet = dataset,
      'Leeren stellt auch nach Sortierung die volle Quelle wieder her');
    Check(FFrame.chkTop500.Enabled,
      'Ohne Filter wird Top 500 wieder verfuegbar');
    CheckEquals(4, dataset.RecordCount);
  finally
    dataset.AfterScroll := nil;
    FFrame.BindeDaten(nil);
    dataset.Free;
  end;
end;

procedure TAuswahlTests.TestTop500BegrenztFilterUndCheckboxErweitert;
var
  dataset, raster: TClientDataSet;
  I: Integer;
begin
  dataset := TClientDataSet.Create(nil);
  try
    dataset.FieldDefs.Add('Nummer', ftInteger);
    dataset.FieldDefs.Add('Name', ftString, 40);
    dataset.FieldDefs.Add('Vornamen', ftString, 40);
    dataset.FieldDefs.Add('Namex', ftString, 60);
    dataset.CreateDataSet;
    for I := 1 to 701 do
      if I <= 100 then
        dataset.AppendRecord([I, 'Person' + IntToStr(I), 'Vorname', ''])
      else
        dataset.AppendRecord([I, 'Muller' + IntToStr(I), 'Vorname', '']);
    FFrame.BindeDaten(dataset);
    FFrame.AuswahlAktivieren;
    Check(FFrame.chkTop500.Enabled, 'Ab 500 Datensaetzen bleibt Top 500 aktivierbar');
    Check(FFrame.chkTop500.Checked, 'Top 500 wird fuer grosse Bestaende aktiviert');
    FFrame.edtSchnellfilter.Text := 'mull';
    FFrame.edtSchnellfilterChange(FFrame.edtSchnellfilter);
    raster := FFrame.dscAuswahl.DataSet as TClientDataSet;
    CheckEquals(500, raster.RecordCount,
      'Top 500 begrenzt die passenden Ausgabesaetze');
    Check(FFrame.chkTop500.Enabled,
      'Bei genau 500 Ergebnissen bleibt die Checkbox verfuegbar');
    Check(raster.Locate('Nummer', 101, []),
      'Treffer nach Quell-Datensatz 100 werden durchsucht');
    Check(raster.Locate('Nummer', 600, []),
      'Der 500. passende Datensatz wird noch ausgegeben');
    Check(not raster.Locate('Nummer', 601, []),
      'Der 501. passende Datensatz wird bei Top 500 ausgelassen');

    FFrame.chkTop500.Checked := False;
    FFrame.chkTop500Click(FFrame.chkTop500);
    raster := FFrame.dscAuswahl.DataSet as TClientDataSet;
    CheckEquals(601, raster.RecordCount,
      'Ohne Top 500 werden alle passenden Datensaetze ausgegeben');
    Check(raster.Locate('Nummer', 701, []),
      'Ohne Top 500 wird auch der letzte Quell-Datensatz gefunden');

    dataset.EmptyDataSet;
    for I := 1 to 500 do
      dataset.AppendRecord([I, 'Person' + IntToStr(I), 'Vorname', '']);
    FFrame.BindeDaten(dataset);
    FFrame.AuswahlAktivieren;
    Check(FFrame.chkTop500.Enabled,
      'Bei genau 500 Datensaetzen ist die Checkbox nicht deaktiviert');
  finally
    FFrame.BindeDaten(nil);
    dataset.Free;
  end;
end;

procedure TAuswahlTests.TestGridHeaderSortiertNachSpalte;
var
  dataset, raster: TClientDataSet;
begin
  dataset := TClientDataSet.Create(nil);
  try
    dataset.FieldDefs.Add('Nummer', ftInteger);
    dataset.FieldDefs.Add('Name', ftString, 40);
    dataset.FieldDefs.Add('Vornamen', ftString, 40);
    dataset.FieldDefs.Add('Namex', ftString, 60);
    dataset.CreateDataSet;
    dataset.AppendRecord([1, 'Zeta', 'Anna', '']);
    dataset.AppendRecord([2, 'Alpha', 'Zach', '']);
    FFrame.BindeDaten(dataset);
    FFrame.AuswahlAktivieren;

    FFrame.GridTitleClick(FFrame.dbgPersonen.Columns[1]);
    raster := FFrame.dscAuswahl.DataSet as TClientDataSet;
    Check(raster <> dataset, 'Header sortiert einen entkoppelten Snapshot');
    raster.First;
    CheckEquals('Alpha', raster.FieldByName('Name').AsString);

    FFrame.GridTitleClick(FFrame.dbgPersonen.Columns[2]);
    raster.First;
    CheckEquals('Anna', raster.FieldByName('Vornamen').AsString);
    CheckEquals('', dataset.IndexFieldNames,
      'Sortierung aendert keine Indexe der gemeinsamen Quelle');
  finally
    FFrame.BindeDaten(nil);
    dataset.Free;
  end;
end;

initialization
  RegisterTest(TAuswahlTests.Suite);
end.
