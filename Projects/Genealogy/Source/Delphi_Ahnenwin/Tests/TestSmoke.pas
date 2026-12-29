unit TestSmoke;

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, DBTables,
  AHNStart, AHNHauptfenster, AHNDatenmodul, AHNBrowserOstern, AHNFamiliengrafik, AHNVerwandtschaftsgrafik, AHNListenParameter;

type
  TSmokeTests = class(TTestCase)
  published
    procedure TestDataModule;
    procedure TestNamenstageOhneMandant;
    procedure TestRenamedForm19Components;
    procedure TestVorfahrenDialogLayout;
    procedure TestVorfahrenListenartVorbereiten;
    procedure TestVorfahrenListenDialogVorbereiten;
    procedure TestNachfahrenListenDialogVorbereiten;
    procedure TestRenamedForm11Components;
    procedure TestRenamedForm13Components;
    procedure TestRenamedForm10Components;
    procedure TestBrowserAnsichtenVorbereiten;
  end;

implementation

uses Windows, GoldenKontext;

procedure TSmokeTests.TestNamenstageOhneMandant;
var
  dm: TDataModule2;
  Vorher, Verzeichnis: string;
  Puffer: array[0..MAX_PATH] of Char;
begin
  Vorher := GetCurrentDir;
  GetTempPath(SizeOf(Puffer), Puffer);
  Verzeichnis := NeuerGoldenOrdner(string(Puffer) + 'AHNNamenstage_' +
    IntToStr(GetCurrentProcessId) + '_');
  try
    Check(SetCurrentDir(Verzeichnis));
    Check(not FileExists('chnt.db'));
    dm := TDataModule2.Create(nil);
    try
      Check(dm.cdsNamenstage.Active);
      Check(dm.dscNamenstage.DataSet = dm.cdsNamenstage);
      CheckEquals(168, dm.BereiteNamenstageVor);
      CheckEquals('Achatius, Achaz', dm.LeseNamenstag(1).Name);
      CheckEquals('Bartholom' + #228 + 'us', dm.LeseNamenstag(25).Name);
      CheckEquals('Lichtme' + #223, dm.LeseNamenstag(98).Name);
      CheckEquals('Zeno', dm.LeseNamenstag(168).Name);
      Check(not dm.cdsNamenstage.FindKey([169]));
      dm.cdsNamenstage.Close;
      CheckEquals(168, dm.BereiteNamenstageVor);
      CheckEquals('Bartholom' + #228 + 'us', dm.LeseNamenstag(25).Name);
      Check(not FileExists('chnt.db'));
    finally
      dm.Free;
    end;
  finally
    SetCurrentDir(Vorher);
    RemoveDir(ExcludeTrailingPathDelimiter(Verzeichnis));
  end;
end;

procedure TSmokeTests.TestDataModule;
var
  dm: TDataModule2;
  AlterIndex: AnsiString;
  Verweis: Integer;
begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  Session.NetFileDir := DatenVerzeichnis;
  dm := TDataModule2.Create(nil);
  try
    Check(Assigned(dm), 'DataModule2 erzeugt');
    Check(dm.tblPersonen.TableName <> '', 'Table1.TableName ist gesetzt');
    Check(dm.ComponentCount > 0, 'DataModule2 hat Komponenten');
    Check(dm.qryAdoptiveltern.Owner = dm);
    Check(dm.dscAdoptiveltern.Owner = dm);
    Check(dm.qryAdoptiveltern.DataSource = dm.dscPersonen);
    Check(dm.tblOFBArbeit.Owner = dm);
    Check(dm.tblGedcomReferenzen.Owner = dm);
    Check(dm.tblOFBArbeitNam.DataSet = dm.tblOFBArbeit);
    Check(dm.tblGedcomReferenzeninh2.DataSet = dm.tblGedcomReferenzen);
    dm.tblOFBArbeit.FileName := '';
    dm.tblOFBArbeit.CreateDataSet;
    dm.tblOFBArbeit.Append;
    dm.tblOFBArbeitProb.AsString := '42';
    dm.tblOFBArbeitNam.AsString := 'Test';
    dm.tblOFBArbeitNm.AsInteger := 17;
    dm.tblOFBArbeit.Post;
    dm.tblOFBArbeit.IndexName := 'Pro';
    Check(dm.tblOFBArbeit.FindKey(['42']), 'OFB-Arbeitsdaten sind indizierbar');
    CheckEquals('Test', dm.tblOFBArbeitNam.AsString);
    dm.tblOFBArbeit.IndexName := 'na';
    Check(dm.LeseOFBVerweis(1000042, AlterIndex, Verweis));
    CheckEquals('na', string(AlterIndex));
    CheckEquals('na', dm.tblOFBArbeit.IndexName);
    CheckEquals(17, Verweis);
    Check(not dm.LeseOFBVerweis(41, AlterIndex, Verweis));
    CheckEquals('na', dm.tblOFBArbeit.IndexName);
    dm.tblGedcomReferenzen.FileName := '';
    dm.tblGedcomReferenzen.CreateDataSet;
    dm.tblGedcomReferenzen.Append;
    dm.tblGedcomReferenzeninh.AsString := 'quelle';
    dm.tblGedcomReferenzeninh2.AsString := 'inhalt';
    dm.tblGedcomReferenzen.Post;
    dm.tblGedcomReferenzen.IndexName := 'ih';
    Check(dm.tblGedcomReferenzen.FindKey(['quelle']), 'GEDCOM-Arbeitsdaten sind indizierbar');
    CheckEquals('inhalt', dm.tblGedcomReferenzeninh2.AsString);
  finally
    dm.Free;
  end;
end;

procedure TSmokeTests.TestRenamedForm19Components;
var
  f: TForm19;
begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  Session.NetFileDir := DatenVerzeichnis;
  Application.Initialize;
  f := TForm19.Create(nil);
  try
    Check(Assigned(f.FindComponent('bbtFertig')), 'bbtFertig vorhanden');
    Check(Assigned(f.FindComponent('bbtAbbruch')), 'bbtAbbruch vorhanden');
    Check(Assigned(f.FindComponent('chkQuellen')), 'chkQuellen vorhanden');
    Check(Assigned(f.FindComponent('cmbListenart')), 'cmbListenart vorhanden');
    Check(Assigned(f.FindComponent('edtGenerationen')), 'edtGenerationen vorhanden');
    Check(f.ComponentCount > 30, 'Form19 hat Komponenten');
  finally
    f.Free;
  end;
end;

procedure TSmokeTests.TestVorfahrenDialogLayout;
var
  f: TForm19;
begin
  f := TForm19.Create(nil);
  try
    f.panListenoptionen.Height := 85;
    f.panListenoptionen.Top := 27;
    f.panListenart.Top := 85;
    f.panGenerationen.Top := 134;
    f.panGenerationen.Height := 115;
    f.edtKekNr.Text := '42';
    f.edtKekNr.Visible := False;
    f.btnKekWeniger.Visible := False;
    f.btnKekMehr.Visible := False;
    f.lblKekNr.Visible := False;
    f.edtKekNr.Enabled := False;
    f.btnKekWeniger.Enabled := False;
    f.btnKekMehr.Enabled := False;
    f.lblKekNr.Enabled := False;
    f.chkNichtehelich.Visible := False;

    f.ZeigeKekNummernEingabe;
    Check(f.edtKekNr.Visible and f.btnKekWeniger.Visible);
    Check(f.btnKekMehr.Visible and f.lblKekNr.Visible);
    CheckEquals(88, f.edtKekNr.Top);
    CheckEquals(90, f.btnKekWeniger.Top);
    CheckEquals(90, f.btnKekMehr.Top);
    CheckEquals(63, f.lblKekNr.Top);
    CheckEquals('42', f.edtKekNr.Text);
    Check(not f.edtKekNr.Enabled and not f.btnKekWeniger.Enabled);
    Check(not f.btnKekMehr.Enabled and not f.lblKekNr.Enabled);
    CheckEquals(85, f.panListenoptionen.Height);
    CheckEquals(27, f.panListenoptionen.Top);
    CheckEquals(85, f.panListenart.Top);
    CheckEquals(134, f.panGenerationen.Top);
    CheckEquals(115, f.panGenerationen.Height);
    Check(not f.chkNichtehelich.Visible);

    f.edtKekNr.Visible := False;
    f.btnKekMehr.Visible := False;
    f.BereiteVorfahrenlistenLayoutVor;
    CheckEquals(55, f.panListenoptionen.Height);
    CheckEquals(55, f.panListenoptionen.Top);
    CheckEquals(73, f.panGenerationen.Height);
    CheckEquals(134, f.panGenerationen.Top);
    CheckEquals(85, f.panListenart.Top);
    Check(f.edtKekNr.Visible and f.btnKekMehr.Visible);
    CheckEquals(88, f.edtKekNr.Top);
    CheckEquals(90, f.btnKekMehr.Top);
    CheckEquals('42', f.edtKekNr.Text);
    Check(not f.edtKekNr.Enabled and not f.btnKekMehr.Enabled);
    Check(not f.chkNichtehelich.Visible);
  finally
    f.Free;
  end;
end;

procedure TSmokeTests.TestVorfahrenListenartVorbereiten;
var
  f: TForm19;
begin
  f := TForm19.Create(nil);
  try
    f.Caption := 'Vorher';
    f.cmbListenart.Items.Add('Alt');
    f.chkNichtehelich.Visible := True;
    f.chkNichtehelich.Checked := True;
    f.chkAndereSchreibweise.Visible := True;
    f.panListenoptionen.Height := 91;
    f.panGenerationen.Height := 102;
    f.edtKekNr.Text := '42';
    f.BereiteVorfahrenlistenAuswahlVor;
    CheckEquals('Parameter f' + #252 + 'r Vorfahrenlisten', f.Caption);
    CheckEquals(2, f.cmbListenart.Items.Count);
    CheckEquals('chronologisch', f.cmbListenart.Items[0]);
    CheckEquals('alphabetisch', f.cmbListenart.Items[1]);
    Check(not f.chkNichtehelich.Visible);
    Check(f.chkNichtehelich.Checked);
    Check(f.chkAndereSchreibweise.Visible);
    CheckEquals(91, f.panListenoptionen.Height);
    CheckEquals(102, f.panGenerationen.Height);
    CheckEquals('42', f.edtKekNr.Text);

    f.cmbListenart.Items.Add('Alt');
    f.chkNichtehelich.Visible := True;
    f.BereiteVorfahrenlistenAuswahlVor;
    CheckEquals(2, f.cmbListenart.Items.Count);
    CheckEquals('chronologisch', f.cmbListenart.Items[0]);
    CheckEquals('alphabetisch', f.cmbListenart.Items[1]);
    Check(not f.chkNichtehelich.Visible);
    Check(f.chkAndereSchreibweise.Visible);
  finally
    f.Free;
  end;
end;

procedure TSmokeTests.TestVorfahrenListenDialogVorbereiten;
var
  f: TForm19;
begin
  f := TForm19.Create(nil);
  try
    f.cmbListenart.Items.Add('Alt');
    f.chkNichtehelich.Visible := True;
    f.chkAndereSchreibweise.Visible := True;
    f.chkAndereSchreibweise.Checked := True;
    f.panListenoptionen.Visible := True;
    f.panListenoptionen.Top := 27;
    f.edtKekNr.Text := '42';
    f.edtKekNr.Visible := False;
    f.edtKekNr.Enabled := False;
    f.btnKekWeniger.Visible := False;
    f.btnKekMehr.Visible := False;
    f.lblKekNr.Visible := False;
    f.RichteVorfahrenlistenFuerListenEin;
    CheckEquals('Parameter f' + #252 + 'r Vorfahrenlisten', f.Caption);
    CheckEquals(2, f.cmbListenart.Items.Count);
    CheckEquals('chronologisch', f.cmbListenart.Items[0]);
    CheckEquals('alphabetisch', f.cmbListenart.Items[1]);
    Check(not f.chkNichtehelich.Visible);
    Check(not f.chkAndereSchreibweise.Visible);
    Check(f.chkAndereSchreibweise.Checked);
    Check(not f.panListenoptionen.Visible);
    CheckEquals(27, f.panListenoptionen.Top);
    CheckEquals(85, f.panListenoptionen.Height);
    CheckEquals(85, f.panListenart.Top);
    CheckEquals(134, f.panGenerationen.Top);
    CheckEquals(115, f.panGenerationen.Height);
    Check(f.edtKekNr.Visible and f.btnKekWeniger.Visible);
    Check(f.btnKekMehr.Visible and f.lblKekNr.Visible);
    CheckEquals(88, f.edtKekNr.Top);
    CheckEquals(90, f.btnKekWeniger.Top);
    CheckEquals(90, f.btnKekMehr.Top);
    CheckEquals(63, f.lblKekNr.Top);
    CheckEquals('42', f.edtKekNr.Text);
    Check(not f.edtKekNr.Enabled);
  finally
    f.Free;
  end;
end;

procedure TSmokeTests.TestNachfahrenListenDialogVorbereiten;
var
  f: TForm19;
begin
  f := TForm19.Create(nil);
  try
    f.RichteVorfahrenlistenFuerListenEin;
    f.panListenoptionen.Visible := True;
    f.panListenoptionen.Top := 27;
    f.chkNichtehelich.Checked := True;
    f.chkAndereSchreibweise.Checked := True;
    f.chkAndereSchreibweise.Enabled := False;
    f.chkQuellen.Checked := True;
    f.edtGenerationen.Text := '8';
    f.edtKekNr.Text := '42';
    f.edtKekNr.Enabled := False;
    f.btnKekWeniger.Enabled := False;
    f.btnKekMehr.Enabled := False;
    f.lblKekNr.Enabled := False;

    f.RichteNachfahrenlistenFuerListenEin;
    CheckEquals('Parameter f' + #252 + 'r Nachfahrenlisten', f.Caption);
    CheckEquals(2, f.cmbListenart.Items.Count);
    CheckEquals('Nachfahrenliste', f.cmbListenart.Items[0]);
    CheckEquals('Stammliste', f.cmbListenart.Items[1]);
    Check(f.chkNichtehelich.Visible and f.chkAndereSchreibweise.Visible);
    Check(f.chkNichtehelich.Checked and f.chkAndereSchreibweise.Checked);
    Check(not f.chkAndereSchreibweise.Enabled);
    Check(f.panListenoptionen.Visible);
    CheckEquals(27, f.panListenoptionen.Top);
    CheckEquals(127, f.panListenoptionen.Height);
    CheckEquals(127, f.panListenart.Top);
    CheckEquals(176, f.panGenerationen.Top);
    CheckEquals(73, f.panGenerationen.Height);
    Check(not f.edtKekNr.Visible and not f.btnKekWeniger.Visible);
    Check(not f.btnKekMehr.Visible and not f.lblKekNr.Visible);
    Check(not f.edtKekNr.Enabled and not f.btnKekWeniger.Enabled);
    Check(not f.btnKekMehr.Enabled and not f.lblKekNr.Enabled);
    CheckEquals(88, f.edtKekNr.Top);
    CheckEquals(90, f.btnKekWeniger.Top);
    CheckEquals(90, f.btnKekMehr.Top);
    CheckEquals(63, f.lblKekNr.Top);
    CheckEquals('42', f.edtKekNr.Text);
    CheckEquals('8', f.edtGenerationen.Text);
    Check(f.chkQuellen.Checked);

    f.RichteVorfahrenlistenFuerListenEin;
    f.cmbListenart.Items.Add('Alt');
    f.RichteNachfahrenlistenFuerListenEin;
    CheckEquals(2, f.cmbListenart.Items.Count);
    CheckEquals('Nachfahrenliste', f.cmbListenart.Items[0]);
    CheckEquals('Stammliste', f.cmbListenart.Items[1]);
    Check(f.chkNichtehelich.Visible and f.chkAndereSchreibweise.Visible);
    Check(not f.edtKekNr.Visible and not f.btnKekMehr.Visible);
    CheckEquals('42', f.edtKekNr.Text);
  finally
    f.Free;
  end;
end;

procedure TSmokeTests.TestRenamedForm11Components;
var
  f: TForm11;
begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  Session.NetFileDir := DatenVerzeichnis;
  Application.Initialize;
  f := TForm11.Create(nil);
  try
    Check(Assigned(f.FindComponent('sbtFertig')), 'sbtFertig vorhanden');
    Check(Assigned(f.FindComponent('pntGrafik')), 'pntGrafik vorhanden');
    Check(Assigned(f.FindComponent('scbGrafik')), 'scbGrafik vorhanden');
  finally
    f.Free;
  end;
end;

procedure TSmokeTests.TestRenamedForm13Components;
var
  f: TForm13;
begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  Session.NetFileDir := DatenVerzeichnis;
  Application.Initialize;
  f := TForm13.Create(nil);
  try
    Check(Assigned(f.FindComponent('btnSymmetrie')), 'btnSymmetrie vorhanden');
    Check(Assigned(f.FindComponent('pntGrafik')), 'pntGrafik vorhanden');
    Check(Assigned(f.FindComponent('memNotizen')), 'memNotizen vorhanden');
  finally
    f.Free;
  end;
end;

procedure TSmokeTests.TestBrowserAnsichtenVorbereiten;
var
  f: TForm10;
begin
  Application.Initialize;
  f := TForm10.Create(nil);
  try
    f.Caption := 'Vorher';
    f.edtURL.Text := '42';
    f.edtURL.Visible := True;
    f.btnVor.Visible := True;
    f.btnZurueck.Visible := True;
    f.sbtZurueck.Visible := False;
    f.sbtVor.Visible := False;
    f.sbtAlle.Visible := True;
    f.edtURL.Enabled := False;
    f.btnVor.Enabled := False;
    f.btnZurueck.Enabled := False;
    f.sbtZurueck.Enabled := False;
    f.sbtVor.Enabled := False;
    f.sbtAlle.Enabled := False;
    f.sbtDrucken.Visible := True;
    f.Width := 760;
    f.Height := 540;

    f.BereiteFamilienblattHTMLVor;
    CheckEquals('Vorher', f.Caption);
    Check(not f.edtURL.Visible and not f.btnVor.Visible);
    Check(not f.btnZurueck.Visible and not f.sbtAlle.Visible);
    Check(f.sbtZurueck.Visible and f.sbtVor.Visible);
    CheckEquals('42', f.edtURL.Text);
    Check(not f.edtURL.Enabled and not f.btnVor.Enabled);
    Check(not f.btnZurueck.Enabled and not f.sbtZurueck.Enabled);
    Check(not f.sbtVor.Enabled and not f.sbtAlle.Enabled);
    Check(f.sbtDrucken.Visible);
    CheckEquals(760, f.Width);
    CheckEquals(540, f.Height);

    f.BereiteNamenstageVor;
    CheckEquals('Christliche Namenstage', f.Caption);
    Check(not f.edtURL.Visible and not f.btnVor.Visible);
    Check(not f.btnZurueck.Visible and not f.sbtAlle.Visible);
    Check(not f.sbtZurueck.Visible and not f.sbtVor.Visible);
    CheckEquals('42', f.edtURL.Text);
    Check(not f.edtURL.Enabled and not f.btnVor.Enabled);
    Check(not f.btnZurueck.Enabled and not f.sbtZurueck.Enabled);
    Check(not f.sbtVor.Enabled and not f.sbtAlle.Enabled);
    Check(f.sbtDrucken.Visible);
    CheckEquals(760, f.Width);
    CheckEquals(540, f.Height);

    f.BereiteFamilienblattHTMLVor;
    CheckEquals('Christliche Namenstage', f.Caption);
    Check(f.sbtZurueck.Visible and f.sbtVor.Visible);
    Check(not f.edtURL.Visible and not f.btnVor.Visible);
    Check(not f.btnZurueck.Visible and not f.sbtAlle.Visible);
  finally
    f.Free;
  end;
end;

procedure TSmokeTests.TestRenamedForm10Components;
var
  f: TForm10;
begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  Session.NetFileDir := DatenVerzeichnis;
  Application.Initialize;
  f := TForm10.Create(nil);
  try
    Check(Assigned(f.FindComponent('wbBrowser')), 'wbBrowser vorhanden');
    Check(Assigned(f.FindComponent('edtURL')), 'edtURL vorhanden');
    Check(Assigned(f.FindComponent('sbtFertig')), 'sbtFertig vorhanden');
  finally
    f.Free;
  end;
end;

initialization
  RegisterTest(TSmokeTests.Suite);
end.
