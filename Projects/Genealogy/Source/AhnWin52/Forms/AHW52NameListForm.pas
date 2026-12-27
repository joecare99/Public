unit AHW52NameListForm;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes, Controls, Forms, StdCtrls, Buttons, ExtCtrls,
  AHW52NameListContracts, AHW52NameListViewModel;

type
  TAHW52NameListForm = class(TForm)
    bbtFertig: TBitBtn;
    btnSuchen: TButton;
    btnSpeichern: TButton;
    chkGenau: TCheckBox;
    lblStatus: TLabel;
    lstNamen: TListBox;
    shpTrennlinie: TShape;
    procedure bbtFertigClick(Sender: TObject);
    procedure lstNamenClick(Sender: TObject);
    procedure lstNamenDblClick(Sender: TObject);
    procedure lstNamenKeyPress(Sender: TObject; var Key: Char);
  private
    FViewModel: IAHW52NameListViewModel;
    procedure NamesChanged(Sender: TObject);
  protected
    function RequestNewName(var ANewName: string): Boolean; virtual;
  public
    destructor Destroy; override;
    procedure SetViewModel(const AViewModel: IAHW52NameListViewModel);
    procedure RefreshNames;
  end;

implementation

uses SysUtils, Dialogs;

{$R *.lfm}

procedure TAHW52NameListForm.SetViewModel(const AViewModel: IAHW52NameListViewModel);
begin
  if FViewModel <> nil then FViewModel.UnsubscribeChanged(@NamesChanged);
  FViewModel := AViewModel;
  if FViewModel <> nil then FViewModel.SubscribeChanged(@NamesChanged);
  RefreshNames;
end;

destructor TAHW52NameListForm.Destroy;
begin
  if FViewModel <> nil then FViewModel.UnsubscribeChanged(@NamesChanged);
  inherited Destroy;
end;

procedure TAHW52NameListForm.NamesChanged(Sender: TObject);
begin
  RefreshNames;
end;

procedure TAHW52NameListForm.RefreshNames;
var
  Items: TAHW52Names;
  I: Integer;
begin
  lstNamen.Clear;
  lstNamen.Hint := 'Namensbearbeitung ist noch nicht verfügbar.';
  if FViewModel = nil then
  begin
    lblStatus.Caption := 'Keine Namensliste verfügbar.';
    Exit;
  end;
  try
    if FViewModel.CanRename then
      lstNamen.Hint := 'Doppelklick oder Eingabetaste zum Umbenennen.';
    FViewModel.Refresh;
    Items := FViewModel.Names;
    for I := 0 to High(Items) do lstNamen.Items.Add(Items[I]);
    if FViewModel.SelectedName <> '' then
      lstNamen.ItemIndex := lstNamen.Items.IndexOf(FViewModel.SelectedName);
    if Length(Items) = 0 then lblStatus.Caption := 'Keine Namen vorhanden.'
    else lblStatus.Caption := '';
  except
    on E: Exception do
    begin
      lstNamen.Clear;
      lblStatus.Caption := 'Namen konnten nicht geladen werden: ' + E.Message;
    end;
  end;
end;

procedure TAHW52NameListForm.lstNamenClick(Sender: TObject);
begin
  if FViewModel = nil then Exit;
  if lstNamen.ItemIndex < 0 then FViewModel.SelectName('')
  else FViewModel.SelectName(lstNamen.Items[lstNamen.ItemIndex]);
end;

function TAHW52NameListForm.RequestNewName(var ANewName: string): Boolean;
begin
  Result := InputQuery('Namens-Verwaltung', 'Neuer Name:', ANewName);
end;

procedure TAHW52NameListForm.lstNamenDblClick(Sender: TObject);
var NewName: string;
begin
  if (FViewModel = nil) or not FViewModel.CanRename or
     (lstNamen.ItemIndex < 0) then Exit;
  lstNamenClick(Sender);
  NewName := FViewModel.SelectedName;
  if Trim(NewName) = '' then Exit;
  if not RequestNewName(NewName) then Exit;
  try
    FViewModel.RenameSelected(NewName);
  except
    on E: Exception do ShowMessage('Name konnte nicht umbenannt werden: ' + E.Message);
  end;
end;

procedure TAHW52NameListForm.lstNamenKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    lstNamenDblClick(Sender);
  end;
end;

procedure TAHW52NameListForm.bbtFertigClick(Sender: TObject);
begin
  ModalResult := mrCancel;
  Close;
end;

end.
