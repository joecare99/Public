unit AHW52DerivedListForm;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, Controls, Forms, StdCtrls, Buttons, ExtCtrls,
  AHW52DerivedListContracts;

type
  TAHW52DerivedListForm = class(TForm)
    bbtFertig: TBitBtn;
    btnSuchen: TButton;
    btnSpeichern: TButton;
    chkGenau: TCheckBox;
    lblStatus: TLabel;
    lstEintraege: TListBox;
    shpTrennlinie: TShape;
    procedure bbtFertigClick(Sender: TObject);
    procedure lstEintraegeClick(Sender: TObject);
    procedure lstEintraegeDblClick(Sender: TObject);
    procedure lstEintraegeKeyPress(Sender: TObject; var Key: Char);
  private
    FViewModel: IAHW52DerivedListViewModel;
    procedure ItemsChanged(Sender: TObject);
  protected
    function RequestNewValue(var ANewValue: string): Boolean; virtual;
  public
    destructor Destroy; override;
    procedure SetViewModel(const AViewModel: IAHW52DerivedListViewModel);
    procedure RefreshItems;
  end;

implementation

uses SysUtils, Dialogs;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TAHW52DerivedListForm.SetViewModel(
  const AViewModel: IAHW52DerivedListViewModel);
begin
  if FViewModel <> nil then FViewModel.UnsubscribeChanged(@ItemsChanged);
  FViewModel := AViewModel;
  if FViewModel <> nil then FViewModel.SubscribeChanged(@ItemsChanged);
  RefreshItems;
end;

destructor TAHW52DerivedListForm.Destroy;
begin
  if FViewModel <> nil then FViewModel.UnsubscribeChanged(@ItemsChanged);
  inherited Destroy;
end;

procedure TAHW52DerivedListForm.ItemsChanged(Sender: TObject);
begin
  RefreshItems;
end;

procedure TAHW52DerivedListForm.RefreshItems;
var
  Items: TAHW52DerivedListItems;
  I: Integer;
begin
  lstEintraege.Clear;
  if FViewModel = nil then
  begin
    lblStatus.Caption := 'Keine Liste verfügbar.';
    Exit;
  end;
  try
    FViewModel.Refresh;
    Items := FViewModel.Items;
    for I := 0 to High(Items) do lstEintraege.Items.Add(Items[I]);
    lstEintraege.ItemIndex := lstEintraege.Items.IndexOf(FViewModel.SelectedItem);
    if FViewModel.CanRename then
      lstEintraege.Hint := 'Doppelklick oder Eingabetaste zum Umbenennen.'
    else
      lstEintraege.Hint := 'Umbenennen ist nicht verfügbar.';
    if Length(Items) = 0 then lblStatus.Caption := 'Keine Einträge vorhanden.'
    else lblStatus.Caption := '';
  except
    on E: Exception do
    begin
      lstEintraege.Clear;
      lblStatus.Caption := 'Liste konnte nicht geladen werden: ' + E.Message;
    end;
  end;
end;

procedure TAHW52DerivedListForm.lstEintraegeClick(Sender: TObject);
begin
  if FViewModel = nil then Exit;
  if lstEintraege.ItemIndex < 0 then FViewModel.SelectItem('')
  else FViewModel.SelectItem(lstEintraege.Items[lstEintraege.ItemIndex]);
end;

function TAHW52DerivedListForm.RequestNewValue(
  var ANewValue: string): Boolean;
begin
  Result := InputQuery(Caption, 'Neuer Eintrag:', ANewValue);
end;

procedure TAHW52DerivedListForm.lstEintraegeDblClick(Sender: TObject);
var NewValue: string;
begin
  if (FViewModel = nil) or not FViewModel.CanRename or
    (lstEintraege.ItemIndex < 0) then Exit;
  lstEintraegeClick(Sender);
  NewValue := FViewModel.SelectedItem;
  if Trim(NewValue) = '' then Exit;
  if not RequestNewValue(NewValue) then Exit;
  try
    FViewModel.RenameSelected(NewValue);
  except
    on E: Exception do
      ShowMessage('Eintrag konnte nicht umbenannt werden: ' + E.Message);
  end;
end;

procedure TAHW52DerivedListForm.lstEintraegeKeyPress(Sender: TObject;
  var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    lstEintraegeDblClick(Sender);
  end;
end;

procedure TAHW52DerivedListForm.bbtFertigClick(Sender: TObject);
begin
  ModalResult := mrCancel;
  Close;
end;

end.
