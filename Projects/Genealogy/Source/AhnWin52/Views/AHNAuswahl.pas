unit AHNAuswahl;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Forms, Controls, DB, DBGrids, StdCtrls,
  GenealogyDataModule;

type
  TAuswahlFrame = class(TFrame)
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
    FSurnameEdit, FGivenNamesEdit: TEdit;
    FNameStatus: TLabel;
    FNumberButton, FNameButton, FNextNameButton: TButton;
    procedure SearchPersonNumber(Sender: TObject);
    procedure PersonNumberKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure SearchPersonName(Sender: TObject);
    procedure SearchNextPersonName(Sender: TObject);
    procedure PersonNameKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FindPersonName(ANext: Boolean);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource);
    procedure UnbindReadOnlySelection;
    procedure BindPersonNumberSearch(AModule: TGenealogyDataModule);
    procedure IndicateReadOnlyDetailsConnected;
    procedure SelectionTabExit(Sender: TObject);
    procedure SelectionTabMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SelectionTabShow(Sender: TObject);
  end;

implementation

uses
  Graphics, LCLType, PersonSearchForm, AHNTextHint;

function EditWidthForHint(const AHint: string): Integer;
var
  Bitmap: TBitmap;
begin
  Bitmap := TBitmap.Create;
  try
    Bitmap.SetSize(1, 1);
    Bitmap.Canvas.Font.Assign(Screen.MenuFont);
    Result := Bitmap.Canvas.TextWidth(AHint) + 18;
  finally
    Bitmap.Free;
  end;
  if Result < 130 then Result := 130;
end;

{$R *.lfm}

destructor TAuswahlFrame.Destroy;
begin
  if FNumberModule <> nil then FNumberModule.RemoveFreeNotification(Self);
  inherited Destroy;
end;

procedure TAuswahlFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FNumberModule) then
    FNumberModule := nil;
end;

procedure TAuswahlFrame.BindReadOnlySelection(ASource: TDataSource);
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
  DBGrid1.Enabled := True;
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
  FReadOnlyNotice.Caption :=
    'Nur Lesen; die übrigen Ansichten folgen dieser Auswahl noch nicht.';
  DBGrid1.Anchors := [akLeft, akTop];
  GridWidth := ClientWidth - DBGrid1.Left * 2;
  GridHeight := ClientHeight - DBGrid1.Top - DBGrid1.Left;
  if GridWidth < 1 then GridWidth := 1;
  if GridHeight < 1 then GridHeight := 1;
  DBGrid1.SetBounds(DBGrid1.Left, DBGrid1.Top, GridWidth, GridHeight);
  DBGrid1.Anchors := [akLeft, akTop, akRight, akBottom];
end;

procedure TAuswahlFrame.UnbindReadOnlySelection;
begin
  if FNumberModule <> nil then FNumberModule.RemoveFreeNotification(Self);
  FNumberModule := nil;
  DBGrid1.DataSource := nil;
  DBGrid1.Enabled := False;
  if FReadOnlyNotice <> nil then
    FReadOnlyNotice.Caption := 'Keine Personenauswahl geöffnet.';
  if FNumberEdit <> nil then
  begin
    FNumberEdit.Clear;
    FNumberEdit.Enabled := False;
  end;
  if FSurnameEdit <> nil then
  begin
    FSurnameEdit.Clear;
    FSurnameEdit.Enabled := False;
  end;
  if FGivenNamesEdit <> nil then
  begin
    FGivenNamesEdit.Clear;
    FGivenNamesEdit.Enabled := False;
  end;
  if FNumberStatus <> nil then FNumberStatus.Caption := '';
  if FNameStatus <> nil then FNameStatus.Caption := '';
  if FNumberButton <> nil then FNumberButton.Enabled := False;
  if FNameButton <> nil then FNameButton.Enabled := False;
  if FNextNameButton <> nil then FNextNameButton.Enabled := False;
end;

procedure TAuswahlFrame.BindPersonNumberSearch(
  AModule: TGenealogyDataModule);
var
  LabelControl, GivenLabel: TLabel;
  Button, NextButton: TButton;
  RowTop, RowHeight, OldGridTop: Integer;
begin
  if (AModule = nil) or (DBGrid1.DataSource = nil) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FNumberModule <> nil then FNumberModule.RemoveFreeNotification(Self);
  FNumberModule := AModule;
  FNumberModule.FreeNotification(Self);
  if FNumberEdit <> nil then
  begin
    FNumberEdit.Enabled := True;
    FSurnameEdit.Enabled := True;
    FGivenNamesEdit.Enabled := True;
    FNumberButton.Enabled := True;
    FNameButton.Enabled := True;
    FNextNameButton.Enabled := True;
    Exit;
  end;

  RowTop := DBGrid1.Top;
  OldGridTop := RowTop;
  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Self;
  LabelControl.Left := DBGrid1.Left;
  LabelControl.Top := RowTop + 4;
  LabelControl.Caption := 'Personennummer:';
  LabelControl.Name := 'PersonNumberLabel';
  LabelControl.Font.Assign(Screen.MenuFont);
  FNumberEdit := TTextHintEdit.Create(Self);
  FNumberEdit.Name := 'PersonNumberEdit';
  FNumberEdit.Text := '';
  FNumberEdit.TextHint := 'Personennummer eingeben';
  FNumberEdit.Parent := Self;
  FNumberEdit.Font.Assign(Screen.MenuFont);
  FNumberEdit.Left := LabelControl.Left + LabelControl.Width + 8;
  FNumberEdit.Top := RowTop;
  FNumberEdit.Width := EditWidthForHint(FNumberEdit.TextHint);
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
  FNumberButton := Button;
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

  RowTop := FNumberStatus.Top + FNumberStatus.Height + 4;
  LabelControl := TLabel.Create(Self);
  LabelControl.Name := 'PersonSurnameLabel';
  LabelControl.Parent := Self;
  LabelControl.Font.Assign(Screen.MenuFont);
  LabelControl.Caption := 'Nachname:';
  LabelControl.SetBounds(DBGrid1.Left, RowTop + 4, LabelControl.Width,
    LabelControl.Height);
  FSurnameEdit := TTextHintEdit.Create(Self);
  FSurnameEdit.Name := 'PersonSurnameEdit';
  FSurnameEdit.Text := '';
  FSurnameEdit.TextHint := 'Name eingeben';
  FSurnameEdit.Parent := Self;
  FSurnameEdit.Font.Assign(Screen.MenuFont);
  FSurnameEdit.SetBounds(LabelControl.Left + LabelControl.Width + 8, RowTop,
    EditWidthForHint(FSurnameEdit.TextHint), FSurnameEdit.Height);
  FSurnameEdit.AnchorToNeighbour(akLeft, 8, LabelControl);
  FSurnameEdit.OnKeyDown := @PersonNameKeyDown;
  GivenLabel := TLabel.Create(Self);
  GivenLabel.Name := 'PersonGivenNamesLabel';
  GivenLabel.Parent := Self;
  GivenLabel.Font.Assign(Screen.MenuFont);
  GivenLabel.Caption := 'Vornamen:';
  GivenLabel.Left := FSurnameEdit.Left + FSurnameEdit.Width + 8;
  GivenLabel.Top := RowTop + 4;
  GivenLabel.AnchorToNeighbour(akLeft, 8, FSurnameEdit);
  FGivenNamesEdit := TTextHintEdit.Create(Self);
  FGivenNamesEdit.Name := 'PersonGivenNamesEdit';
  FGivenNamesEdit.Text := '';
  FGivenNamesEdit.TextHint := 'Vorname (optional)';
  FGivenNamesEdit.Parent := Self;
  FGivenNamesEdit.Font.Assign(Screen.MenuFont);
  FGivenNamesEdit.SetBounds(GivenLabel.Left + GivenLabel.Width + 8, RowTop,
    EditWidthForHint(FGivenNamesEdit.TextHint), FGivenNamesEdit.Height);
  FGivenNamesEdit.AnchorToNeighbour(akLeft, 8, GivenLabel);
  FGivenNamesEdit.OnKeyDown := @PersonNameKeyDown;
  Button := TButton.Create(Self);
  Button.Name := 'FindPersonNameButton';
  Button.Parent := Self;
  Button.Font.Assign(Screen.MenuFont);
  Button.AutoSize := True;
  Button.Caption := 'Suchen';
  Button.Left := FGivenNamesEdit.Left + FGivenNamesEdit.Width + 8;
  Button.Top := RowTop;
  Button.AnchorToNeighbour(akLeft, 8, FGivenNamesEdit);
  Button.OnClick := @SearchPersonName;
  FNameButton := Button;
  NextButton := TButton.Create(Self);
  NextButton.Name := 'FindNextPersonNameButton';
  NextButton.Parent := Self;
  NextButton.Font.Assign(Screen.MenuFont);
  NextButton.AutoSize := True;
  NextButton.Caption := 'Nächster';
  NextButton.Hint := 'Nächster Treffer in Tabellenreihenfolge; am Ende von vorn.';
  NextButton.ShowHint := True;
  NextButton.Left := Button.Left + Button.Width + 8;
  NextButton.Top := RowTop;
  NextButton.AnchorToNeighbour(akLeft, 8, Button);
  NextButton.OnClick := @SearchNextPersonName;
  FNextNameButton := NextButton;
  RowHeight := FSurnameEdit.Height;
  if FGivenNamesEdit.Height > RowHeight then RowHeight := FGivenNamesEdit.Height;
  if Button.Height > RowHeight then RowHeight := Button.Height;
  if NextButton.Height > RowHeight then RowHeight := NextButton.Height;
  FNameStatus := TLabel.Create(Self);
  FNameStatus.Name := 'PersonNameStatus';
  FNameStatus.Caption := '';
  FNameStatus.Parent := Self;
  FNameStatus.Font.Assign(Screen.MenuFont);
  FNameStatus.AutoSize := False;
  FNameStatus.SetBounds(DBGrid1.Left, RowTop + RowHeight + 4,
    ClientWidth - DBGrid1.Left * 2, RowHeight);
  FNameStatus.Anchors := [akLeft, akTop, akRight];
  DBGrid1.Top := FNameStatus.Top + FNameStatus.Height + 4;
  DBGrid1.Height := DBGrid1.Height - (DBGrid1.Top - OldGridTop);
  Realign;
end;

procedure TAuswahlFrame.FindPersonName(ANext: Boolean);
var
  ResultCode: TConfiguredPersonNameResult;
begin
  if FNumberModule = nil then
  begin
    FNameStatus.Caption := 'Personenauswahl ist nicht verfügbar.';
    Exit;
  end;
  try
    ResultCode := FNumberModule.SelectConfiguredPersonName(DBGrid1.DataSource,
      FSurnameEdit.Text, FGivenNamesEdit.Text, ANext);
    case ResultCode of
      cnsFound: FNameStatus.Caption := 'Passende Person ausgewählt.';
      cnsNotFound: FNameStatus.Caption := 'Kein passender Name gefunden.';
      cnsInvalid: FNameStatus.Caption := 'Bitte einen gültigen Namen eingeben.';
      cnsUnavailable: FNameStatus.Caption := 'Personenauswahl ist nicht verfügbar.';
    end;
  except
    FNameStatus.Caption := 'Namenssuche fehlgeschlagen.';
  end;
end;

procedure TAuswahlFrame.SearchPersonName(Sender: TObject);
begin
  FindPersonName(False);
end;

procedure TAuswahlFrame.SearchNextPersonName(Sender: TObject);
begin
  FindPersonName(True);
end;

procedure TAuswahlFrame.PersonNameKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    FindPersonName(False);
  end;
end;

procedure TAuswahlFrame.SearchPersonNumber(Sender: TObject);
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

procedure TAuswahlFrame.PersonNumberKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    SearchPersonNumber(Sender);
  end;
end;

procedure TAuswahlFrame.IndicateReadOnlyDetailsConnected;
begin
  if FReadOnlyNotice <> nil then
    FReadOnlyNotice.Caption :=
      'Nur Lesen; der Details-Tab folgt der Auswahl, weitere Tabs noch nicht.';
end;

procedure TAuswahlFrame.DBGrid1DblClick(Sender: TObject);
begin
end;

procedure TAuswahlFrame.DBGrid1KeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
end;

procedure TAuswahlFrame.SelectionTabExit(Sender: TObject);
begin
end;

procedure TAuswahlFrame.SelectionTabMouseDown(Sender: TObject;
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

procedure TAuswahlFrame.SelectionTabShow(Sender: TObject);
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
