unit TestSmoke;

interface

uses
  TestFramework, SysUtils, Classes, Forms, Controls, DBTables,
  AHNStart, AHNHauptfenster, AHNDatenmodul, AHNBrowserOstern, AHNFamiliengrafik, AHNVerwandtschaftsgrafik, AHNListenParameter;

type
  TSmokeTests = class(TTestCase)
  published
    procedure TestDataModule;
    procedure TestRenamedForm19Components;
    procedure TestRenamedForm11Components;
    procedure TestRenamedForm13Components;
    procedure TestRenamedForm10Components;
  end;

implementation

procedure TSmokeTests.TestDataModule;
var
  dm: TDataModule2;
begin
  SetCurrentDir(DatenVerzeichnisSetzen);
  Session.NetFileDir := DatenVerzeichnis;
  dm := TDataModule2.Create(nil);
  try
    Check(Assigned(dm), 'DataModule2 erzeugt');
    Check(dm.tblPersonen.TableName <> '', 'Table1.TableName ist gesetzt');
    Check(dm.ComponentCount > 0, 'DataModule2 hat Komponenten');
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
