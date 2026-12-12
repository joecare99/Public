unit AHW52PersonSelectionFrame;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Forms, Controls, DB, DBGrids, StdCtrls,
  GenealogyDataModule;

type
  TAHW52PersonSelectionFrame = class(TFrame)
  published
    DBGrid1: TDBGrid;
    procedure DBGrid1DblClick(Sender: TObject);
    procedure DBGrid1KeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    FReadOnlyNotice: TLabel;
    FNumberModule: TGenealogyDataModule;
    FNumberEdit: TEdit;
    FNumberStatus: TLabel;
    procedure SearchPersonNumber(Sender: TObject);
    procedure PersonNumberKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource);
    procedure BindPersonNumberSearch(AModule: TGenealogyDataModule);
    procedure IndicateReadOnlyDetailsConnected;
    procedure SelectionTabExit(Sender: TObject);
    procedure SelectionTabMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SelectionTabShow(Sender: TObject);
  end;

implementation

uses
  LCLType, PersonSearchForm;

{$R *.lfm}

destructor TAHW52PersonSelectionFrame.Destroy;
begin
  if FNumberModule <> nil then FNumberModule.RemoveFreeNotification(Self);
  inherited Destroy;
end;

procedure TAHW52PersonSelectionFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FNumberModule) then
    FNumberModule := nil;
end;

procedure TAHW52PersonSelectionFrame.BindReadOnlySelection(ASource: TDataSource);
var
  Index, GridWidth, GridHeight: Integer;
begin
  if (ASource = nil) or (ASource.DataSet = nil) or
     not ASource.DataSet.Active or ASource.AutoEdit then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  DBGrid1.ReadOnly := True;
  DBGrid1.Font.Assign(Screen.MenuFont);
  DBGrid1.TitleFont.Assign(Screen.MenuFont);
  DBGrid1.Hint := 'Personen lesend anzeigen; weitere Ansichten sind noch nicht verbunden.';
  for Index := 0 to DBGrid1.Columns.Count - 1 do
    DBGrid1.Columns[Index].Visible := (Index < 8) and
      (ASource.DataSet.FindField(DBGrid1.Columns[Index].FieldName) <> nil);
  DBGrid1.DataSource := ASource;
  if FReadOnlyNotice = nil then
  begin
    FReadOnlyNotice := TLabel.Create(Self);
    FReadOnlyNotice.Name := 'ReadOnlySelectionNotice';
    FReadOnlyNotice.Parent := Self;
    FReadOnlyNotice.Left := DBGrid1.Left;
    FReadOnlyNotice.Top := DBGrid1.Top;
    FReadOnlyNotice.Caption :=
      'Nur Lesen; die übrigen Ansichten folgen dieser Auswahl noch nicht.';
    DBGrid1.Top := FReadOnlyNotice.Top + FReadOnlyNotice.Height + 4;
    DBGrid1.Height := DBGrid1.Height - FReadOnlyNotice.Height - 4;
  end;
  DBGrid1.Anchors := [akLeft, akTop];
  GridWidth := ClientWidth - DBGrid1.Left * 2;
  GridHeight := ClientHeight - DBGrid1.Top - DBGrid1.Left;
  if GridWidth < 1 then GridWidth := 1;
  if GridHeight < 1 then GridHeight := 1;
  DBGrid1.SetBounds(DBGrid1.Left, DBGrid1.Top, GridWidth, GridHeight);
  DBGrid1.Anchors := [akLeft, akTop, akRight, akBottom];
end;

procedure TAHW52PersonSelectionFrame.BindPersonNumberSearch(
  AModule: TGenealogyDataModule);
var
  LabelControl: TLabel;
  Button: TButton;
  RowTop, RowHeight: Integer;
begin
  if (AModule = nil) or (DBGrid1.DataSource = nil) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FNumberModule <> nil then FNumberModule.RemoveFreeNotification(Self);
  FNumberModule := AModule;
  FNumberModule.FreeNotification(Self);
  if FNumberEdit <> nil then Exit;

  RowTop := DBGrid1.Top;
  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Self;
  LabelControl.Left := DBGrid1.Left;
  LabelControl.Top := RowTop + 4;
  LabelControl.Caption := 'Personennummer:';
  LabelControl.Name := 'PersonNumberLabel';
  LabelControl.Font.Assign(Screen.MenuFont);
  FNumberEdit := TEdit.Create(Self);
  FNumberEdit.Name := 'PersonNumberEdit';
  FNumberEdit.Text := '';
  FNumberEdit.Parent := Self;
  FNumberEdit.Font.Assign(Screen.MenuFont);
  FNumberEdit.Left := LabelControl.Left + LabelControl.Width + 8;
  FNumberEdit.Top := RowTop;
  FNumberEdit.Width := 130;
  FNumberEdit.AnchorToNeighbour(akLeft, 8, LabelControl);
  FNumberEdit.OnKeyDown := @PersonNumberKeyDown;
  Button := TButton.Create(Self);
  Button.Name := 'FindPersonNumberButton';
  Button.Parent := Self;
  Button.Font.Assign(Screen.MenuFont);
  Button.AutoSize := True;
  Button.Caption := 'Suchen';
  Button.Left := FNumberEdit.Left + FNumberEdit.Width + 8;
  Button.Top := RowTop;
  Button.AnchorToNeighbour(akLeft, 8, FNumberEdit);
  Button.OnClick := @SearchPersonNumber;
  FNumberStatus := TLabel.Create(Self);
  FNumberStatus.Name := 'PersonNumberStatus';
  FNumberStatus.Caption := '';
  FNumberStatus.Parent := Self;
  FNumberStatus.Font.Assign(Screen.MenuFont);
  FNumberStatus.AutoSize := False;
  FNumberStatus.Left := DBGrid1.Left;
  RowHeight := FNumberEdit.Height;
  if Button.Height > RowHeight then RowHeight := Button.Height;
  FNumberStatus.Height := RowHeight;
  FNumberStatus.Width := ClientWidth - FNumberStatus.Left * 2;
  FNumberStatus.Anchors := [akLeft, akTop, akRight];
  FNumberStatus.Top := RowTop + RowHeight + 4;
  DBGrid1.Top := FNumberStatus.Top + FNumberStatus.Height + 4;
  DBGrid1.Height := DBGrid1.Height - (DBGrid1.Top - RowTop);
  Realign;
end;

procedure TAHW52PersonSelectionFrame.SearchPersonNumber(Sender: TObject);
var
  InputText: string;
  Number, I: Integer;
  ResultCode: TConfiguredPersonNumberResult;
begin
  InputText := Trim(FNumberEdit.Text);
  if InputText <> '' then
    for I := 1 to Length(InputText) do
      if not (InputText[I] in ['0'..'9']) then
      begin
        FNumberStatus.Caption := 'Bitte eine positive Personennummer eingeben.';
        Exit;
      end;
  if (InputText = '') or not TryStrToInt(InputText, Number) or (Number <= 0) then
  begin
    FNumberStatus.Caption := 'Bitte eine positive Personennummer eingeben.';
    Exit;
  end;
  if FNumberModule = nil then
  begin
    FNumberStatus.Caption := 'Personenauswahl ist nicht verfügbar.';
    Exit;
  end;
  try
    ResultCode := FNumberModule.SelectConfiguredPersonNumber(
      DBGrid1.DataSource, Number);
    case ResultCode of
      cpnFound: FNumberStatus.Caption := 'Person ausgewählt.';
      cpnNotFound: FNumberStatus.Caption := 'Personennummer nicht gefunden.';
      cpnAmbiguous: FNumberStatus.Caption := 'Personennummer ist mehrfach vorhanden.';
      cpnUnavailable: FNumberStatus.Caption := 'Personenauswahl ist nicht verfügbar.';
    end;
  except
    FNumberStatus.Caption := 'Personensuche fehlgeschlagen.';
  end;
end;

procedure TAHW52PersonSelectionFrame.PersonNumberKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    SearchPersonNumber(Sender);
  end;
end;

procedure TAHW52PersonSelectionFrame.IndicateReadOnlyDetailsConnected;
begin
  if FReadOnlyNotice <> nil then
    FReadOnlyNotice.Caption :=
      'Nur Lesen; der Details-Tab folgt der Auswahl, weitere Tabs noch nicht.';
end;

procedure TAHW52PersonSelectionFrame.DBGrid1DblClick(Sender: TObject);
begin
end;

procedure TAHW52PersonSelectionFrame.DBGrid1KeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
end;

procedure TAHW52PersonSelectionFrame.SelectionTabExit(Sender: TObject);
begin
end;

procedure TAHW52PersonSelectionFrame.SelectionTabMouseDown(Sender: TObject;
  Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button <> mbRight then
    Exit;
  if PersonSearchDialog = nil then
    raise EInvalidOperation.Create(
      'The person-search dialog must be created before right-click selection.');
  PersonSearchDialog.ShowForSelection;
end;

procedure TAHW52PersonSelectionFrame.SelectionTabShow(Sender: TObject);
var
  I, MinYearWidth, MinNumberWidth: Integer;
begin
  if FNumberEdit = nil then Exit;
  DBGrid1.Canvas.Font.Assign(DBGrid1.Font);
  MinYearWidth := DBGrid1.Canvas.TextWidth('0000') + 16;
  MinNumberWidth := DBGrid1.Canvas.TextWidth('2147483647') + 16;
  for I := 0 to DBGrid1.Columns.Count - 1 do
  begin
    if (DBGrid1.Columns[I].FieldName = 'Gebjahr') or
       (DBGrid1.Columns[I].FieldName = 'Taufjahr') or
       (DBGrid1.Columns[I].FieldName = 'Stjahr') then
      if DBGrid1.Columns[I].Width < MinYearWidth then
        DBGrid1.Columns[I].Width := MinYearWidth;
    if (DBGrid1.Columns[I].FieldName = 'Nummer') and
       (DBGrid1.Columns[I].Width < MinNumberWidth) then
      DBGrid1.Columns[I].Width := MinNumberWidth;
  end;
end;

end.
