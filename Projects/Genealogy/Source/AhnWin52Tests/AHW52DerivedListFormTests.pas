unit AHW52DerivedListFormTests;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, fpcunit, testregistry, AHW52DerivedListForm,
  AHW52DerivedListContracts;

type
  TAHW52DerivedListFormTests = class(TTestCase)
  published
    procedure TestSelectionTracksListClickAndClear;
    procedure TestReadOnlyDoubleClickDoesNotRequestRename;
    procedure TestDoubleClickRenamesSelectedItem;
    procedure TestEnterRenamesSelectedItem;
    procedure TestCancelledRenameDoesNotChangeItem;
    procedure TestFinishCancelsDialog;
  end;

implementation

uses
  Forms, StdCtrls, Buttons, Controls, SysUtils;

type
  TTestDerivedListForm = class(TAHW52DerivedListForm)
  public
    PromptCount: Integer;
    PromptAccepted: Boolean;
    PromptValue: string;
  protected
    function RequestNewValue(var ANewValue: string): Boolean; override;
  end;

  TStubDerivedListViewModel = class(TInterfacedObject,
    IAHW52DerivedListViewModel)
  private
    FItems: TAHW52DerivedListItems;
    FSelectedItem: string;
    FCanRename: Boolean;
    FRenameCount: Integer;
    FLastRename: string;
  public
    constructor Create(const AItems: array of string; ACanRename: Boolean);
    procedure Refresh;
    function Items: TAHW52DerivedListItems;
    procedure SelectItem(const AValue: string);
    function SelectedItem: string;
    function CanRename: Boolean;
    procedure RenameSelected(const ANewValue: string);
    procedure SubscribeChanged(AHandler: TNotifyEvent);
    procedure UnsubscribeChanged(AHandler: TNotifyEvent);
    property RenameCount: Integer read FRenameCount;
    property LastRename: string read FLastRename;
  end;

function TTestDerivedListForm.RequestNewValue(
  var ANewValue: string): Boolean;
begin
  Inc(PromptCount);
  ANewValue := PromptValue;
  Result := PromptAccepted;
end;

constructor TStubDerivedListViewModel.Create(const AItems: array of string;
  ACanRename: Boolean);
var
  I: Integer;
begin
  inherited Create;
  SetLength(FItems, Length(AItems));
  for I := 0 to High(AItems) do
    FItems[I] := AItems[I];
  FCanRename := ACanRename;
end;

procedure TStubDerivedListViewModel.Refresh;
begin
end;

function TStubDerivedListViewModel.Items: TAHW52DerivedListItems;
begin
  Result := Copy(FItems, 0, Length(FItems));
end;

procedure TStubDerivedListViewModel.SelectItem(const AValue: string);
var
  I: Integer;
begin
  FSelectedItem := '';
  for I := 0 to High(FItems) do
    if FItems[I] = AValue then
    begin
      FSelectedItem := AValue;
      Exit;
    end;
end;

function TStubDerivedListViewModel.SelectedItem: string;
begin
  Result := FSelectedItem;
end;

function TStubDerivedListViewModel.CanRename: Boolean;
begin
  Result := FCanRename;
end;

procedure TStubDerivedListViewModel.RenameSelected(const ANewValue: string);
begin
  if FSelectedItem = '' then
    raise EInvalidOperation.Create('Kein Eintrag ausgewählt.');
  Inc(FRenameCount);
  FLastRename := ANewValue;
end;

procedure TStubDerivedListViewModel.SubscribeChanged(AHandler: TNotifyEvent);
begin
  if Assigned(AHandler) then ;
end;

procedure TStubDerivedListViewModel.UnsubscribeChanged(AHandler: TNotifyEvent);
begin
  if Assigned(AHandler) then ;
end;

procedure PrepareForm(AForm: TTestDerivedListForm;
  const AViewModel: IAHW52DerivedListViewModel);
begin
  AForm.lstEintraege := TListBox.Create(AForm);
  AForm.lblStatus := TLabel.Create(AForm);
  AForm.bbtFertig := TBitBtn.Create(AForm);
  AForm.SetViewModel(AViewModel);
end;

procedure TAHW52DerivedListFormTests.TestSelectionTracksListClickAndClear;
var
  ViewModelObject: TStubDerivedListViewModel;
  ViewModel: IAHW52DerivedListViewModel;
  Form: TTestDerivedListForm;
begin
  Application.Initialize;
  ViewModelObject := TStubDerivedListViewModel.Create(
    ['Anton', 'Berta'], False);
  ViewModel := ViewModelObject;
  Form := TTestDerivedListForm.CreateNew(nil);
  try
    PrepareForm(Form, ViewModel);
    AssertEquals(2, Form.lstEintraege.Items.Count);
    Form.lstEintraege.ItemIndex := 1;
    Form.lstEintraegeClick(Form.lstEintraege);
    AssertEquals('Berta', ViewModel.SelectedItem);
    Form.lstEintraege.ItemIndex := -1;
    Form.lstEintraegeClick(Form.lstEintraege);
    AssertEquals('', ViewModel.SelectedItem);
  finally
    Form.Free;
    ViewModel := nil;
  end;
end;

procedure TAHW52DerivedListFormTests.
  TestReadOnlyDoubleClickDoesNotRequestRename;
var
  ViewModelObject: TStubDerivedListViewModel;
  ViewModel: IAHW52DerivedListViewModel;
  Form: TTestDerivedListForm;
begin
  Application.Initialize;
  ViewModelObject := TStubDerivedListViewModel.Create(['Anton'], False);
  ViewModel := ViewModelObject;
  Form := TTestDerivedListForm.CreateNew(nil);
  try
    PrepareForm(Form, ViewModel);
    AssertEquals('Umbenennen ist nicht verfügbar.',
      Form.lstEintraege.Hint);
    Form.lstEintraege.ItemIndex := 0;
    Form.lstEintraegeDblClick(Form.lstEintraege);
    AssertEquals(0, Form.PromptCount);
    AssertEquals(0, ViewModelObject.RenameCount);
  finally
    Form.Free;
    ViewModel := nil;
  end;
end;

procedure TAHW52DerivedListFormTests.TestDoubleClickRenamesSelectedItem;
var
  ViewModelObject: TStubDerivedListViewModel;
  ViewModel: IAHW52DerivedListViewModel;
  Form: TTestDerivedListForm;
begin
  Application.Initialize;
  ViewModelObject := TStubDerivedListViewModel.Create(['Anton'], True);
  ViewModel := ViewModelObject;
  Form := TTestDerivedListForm.CreateNew(nil);
  try
    PrepareForm(Form, ViewModel);
    Form.PromptAccepted := True;
    Form.PromptValue := 'Anders';
    Form.lstEintraege.ItemIndex := 0;
    Form.lstEintraegeDblClick(Form.lstEintraege);
    AssertEquals(1, Form.PromptCount);
    AssertEquals(1, ViewModelObject.RenameCount);
    AssertEquals('Anders', ViewModelObject.LastRename);
  finally
    Form.Free;
    ViewModel := nil;
  end;
end;

procedure TAHW52DerivedListFormTests.TestEnterRenamesSelectedItem;
var
  ViewModelObject: TStubDerivedListViewModel;
  ViewModel: IAHW52DerivedListViewModel;
  Form: TTestDerivedListForm;
  Key: Char;
begin
  Application.Initialize;
  ViewModelObject := TStubDerivedListViewModel.Create(['Anton'], True);
  ViewModel := ViewModelObject;
  Form := TTestDerivedListForm.CreateNew(nil);
  try
    PrepareForm(Form, ViewModel);
    Form.PromptAccepted := True;
    Form.PromptValue := 'Anders';
    Form.lstEintraege.ItemIndex := 0;
    Key := #13;
    Form.lstEintraegeKeyPress(Form.lstEintraege, Key);
    AssertEquals(#0, Key);
    AssertEquals(1, Form.PromptCount);
    AssertEquals(1, ViewModelObject.RenameCount);
    AssertEquals('Anders', ViewModelObject.LastRename);
  finally
    Form.Free;
    ViewModel := nil;
  end;
end;

procedure TAHW52DerivedListFormTests.TestCancelledRenameDoesNotChangeItem;
var
  ViewModelObject: TStubDerivedListViewModel;
  ViewModel: IAHW52DerivedListViewModel;
  Form: TTestDerivedListForm;
begin
  Application.Initialize;
  ViewModelObject := TStubDerivedListViewModel.Create(['Anton'], True);
  ViewModel := ViewModelObject;
  Form := TTestDerivedListForm.CreateNew(nil);
  try
    PrepareForm(Form, ViewModel);
    Form.PromptValue := 'Anders';
    Form.lstEintraege.ItemIndex := 0;
    Form.lstEintraegeDblClick(Form.lstEintraege);
    AssertEquals(1, Form.PromptCount);
    AssertEquals(0, ViewModelObject.RenameCount);
  finally
    Form.Free;
    ViewModel := nil;
  end;
end;

procedure TAHW52DerivedListFormTests.TestFinishCancelsDialog;
var
  ViewModelObject: TStubDerivedListViewModel;
  ViewModel: IAHW52DerivedListViewModel;
  Form: TTestDerivedListForm;
begin
  Application.Initialize;
  ViewModelObject := TStubDerivedListViewModel.Create(['Anton'], False);
  ViewModel := ViewModelObject;
  Form := TTestDerivedListForm.CreateNew(nil);
  try
    PrepareForm(Form, ViewModel);
    Form.bbtFertigClick(Form.bbtFertig);
    AssertEquals(mrCancel, Form.ModalResult);
  finally
    Form.Free;
    ViewModel := nil;
  end;
end;

initialization
  RegisterTest(TAHW52DerivedListFormTests);

end.
