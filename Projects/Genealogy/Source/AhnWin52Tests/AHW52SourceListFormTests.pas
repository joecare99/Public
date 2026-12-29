unit AHW52SourceListFormTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  fpcunit, testregistry;

type
  TTestAHW52SourceListForm = class(TTestCase)
  published
    procedure TestReferenceLayoutAndInjectedTitles;
    procedure TestRefreshKeepsOrClearsSelection;
    procedure TestFailedRefreshClearsOldTitles;
  end;

implementation

uses
  SysUtils, Forms, AHNQuellenliste, AHW52SourceListContracts,
  AHW52SourceListViewModel;

type
  TSourceListStub = class(TInterfacedObject, IAHW52SourceListRepository)
  public
    Values: TAHW52SourceTitles;
    Fail: Boolean;
    function ReadSourceTitles: TAHW52SourceTitles;
  end;

function TSourceListStub.ReadSourceTitles: TAHW52SourceTitles;
begin
  if Fail then raise Exception.Create('Testfehler');
  Result := Copy(Values, 0, Length(Values));
end;

procedure TTestAHW52SourceListForm.TestReferenceLayoutAndInjectedTitles;
var
  Form: TForm29;
  Stub: TSourceListStub;
  Repository: IAHW52SourceListRepository;
  ViewModel: IAHW52SourceListViewModel;
begin
  Application.Initialize;
  Stub := TSourceListStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 2);
  Stub.Values[0] := 'Zweite Quelle';
  Stub.Values[1] := 'Ältere Quelle';
  ViewModel := CreateAHW52SourceListViewModel(Repository);
  Form := TForm29.Create(nil);
  try
    Form.SetViewModel(ViewModel);
    AssertEquals('Quellen-Verwaltung', Form.Caption);
    AssertEquals(555, Form.ClientWidth);
    AssertEquals(566, Form.ClientHeight);
    AssertEquals(2, Form.lstQuellen.Count);
    AssertTrue(Form.lstQuellen.Items.IndexOf('Ältere Quelle') >= 0);
    AssertFalse(Form.btnSuchen.Enabled);
    AssertFalse(Form.btnSpeichern.Enabled);
    AssertFalse(Form.chkGenau.Enabled);
    Form.lstQuellen.ItemIndex := Form.lstQuellen.Items.IndexOf('Ältere Quelle');
    Form.lstQuellenClick(Form.lstQuellen);
    AssertEquals('Ältere Quelle', ViewModel.SelectedTitle);
    Form.lstQuellen.ItemIndex := -1;
    Form.lstQuellenClick(Form.lstQuellen);
    AssertEquals('', ViewModel.SelectedTitle);
  finally
    Form.Free;
  end;
end;

procedure TTestAHW52SourceListForm.TestRefreshKeepsOrClearsSelection;
var
  Stub: TSourceListStub;
  Repository: IAHW52SourceListRepository;
  ViewModel: IAHW52SourceListViewModel;
  CopyOfTitles: TAHW52SourceTitles;
begin
  Stub := TSourceListStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 2);
  Stub.Values[0] := 'A';
  Stub.Values[1] := 'B';
  ViewModel := CreateAHW52SourceListViewModel(Repository);
  ViewModel.Refresh;
  ViewModel.SelectTitle('B');
  CopyOfTitles := ViewModel.Titles;
  CopyOfTitles[1] := 'changed';
  ViewModel.Refresh;
  AssertEquals('B', ViewModel.SelectedTitle);
  SetLength(Stub.Values, 1);
  ViewModel.Refresh;
  AssertEquals('', ViewModel.SelectedTitle);
  ViewModel.SelectTitle('missing');
  AssertEquals('', ViewModel.SelectedTitle);
end;

procedure TTestAHW52SourceListForm.TestFailedRefreshClearsOldTitles;
var
  Form: TForm29;
  Stub: TSourceListStub;
  Repository: IAHW52SourceListRepository;
  ViewModel: IAHW52SourceListViewModel;
begin
  Application.Initialize;
  Stub := TSourceListStub.Create;
  Repository := Stub;
  SetLength(Stub.Values, 1);
  Stub.Values[0] := 'Vorher';
  ViewModel := CreateAHW52SourceListViewModel(Repository);
  Form := TForm29.Create(nil);
  try
    Form.SetViewModel(ViewModel);
    Form.lstQuellen.ItemIndex := 0;
    Form.lstQuellenClick(Form.lstQuellen);
    Stub.Fail := True;
    Form.RefreshSources;
    AssertEquals(0, Form.lstQuellen.Count);
    AssertEquals('', ViewModel.SelectedTitle);
    AssertEquals(0, Length(ViewModel.Titles));
    AssertTrue(Pos('Testfehler', Form.lblStatus.Caption) > 0);
    Form.SetViewModel(nil);
    AssertEquals('Keine Quellenliste verfügbar.', Form.lblStatus.Caption);
  finally
    Form.Free;
  end;
end;

initialization
  RegisterTest(TTestAHW52SourceListForm);

end.
