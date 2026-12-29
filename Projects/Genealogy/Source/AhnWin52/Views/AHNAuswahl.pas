unit AHNAuswahl;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Forms, Controls, DB, DBGrids, StdCtrls,
  AHNDatenmodul;

type
  TAHW52AuswahlPersonOeffnen = procedure(ANumber: LongInt) of object;

  TAuswahlFrame = class(TFrame)
  published
    dbgPersonen: TDBGrid;
    procedure GridDblClick(Sender: TObject);
    procedure GridKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure GridTitleClick(Column: TColumn);
  private
    FReadOnlyNotice: TLabel;
    FNumberModule: TDataModule2;
    FNumberEdit: TEdit;
    FNumberStatus: TLabel;
    FSurnameEdit, FGivenNamesEdit: TEdit;
    FNameStatus: TLabel;
    FNumberButton, FNameButton, FNextNameButton: TButton;
    FOpenPerson: TAHW52AuswahlPersonOeffnen;
    FIndependentList: Boolean;
    FSortField: string;
    FSortDescending: Boolean;
    procedure SearchPersonNumber(Sender: TObject);
    procedure PersonNumberKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure SearchPersonName(Sender: TObject);
    procedure SearchNextPersonName(Sender: TObject);
    procedure PersonNameKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FindPersonName(ANext: Boolean);
    procedure OpenSelectedPerson;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource);
    procedure BindIndependentSelection(AListSource: TDataSource;
      const AOpenPerson: TAHW52AuswahlPersonOeffnen);
    procedure UnbindReadOnlySelection;
    procedure BindPersonNumberSearch(AModule: TDataModule2);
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
{$WARN 5024 OFF}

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
  dbgPersonen.ReadOnly := True;
  dbgPersonen.Font.Assign(Screen.MenuFont);
  dbgPersonen.TitleFont.Assign(Screen.MenuFont);
  dbgPersonen.Hint := 'Personen lesend anzeigen; weitere Ansichten sind noch nicht verbunden.';
  for Index := 0 to dbgPersonen.Columns.Count - 1 do
    dbgPersonen.Columns[Index].Visible := (Index < 8) and
      (ASource.DataSet.FindField(dbgPersonen.Columns[Index].FieldName) <> nil);
  dbgPersonen.DataSource := ASource;
  dbgPersonen.Enabled := True;
  if FReadOnlyNotice = nil then
  begin
    FReadOnlyNotice := TLabel.Create(Self);
    FReadOnlyNotice.Name := 'ReadOnlySelectionNotice';
    FReadOnlyNotice.Parent := Self;
    FReadOnlyNotice.Left := dbgPersonen.Left;
    FReadOnlyNotice.Top := dbgPersonen.Top;
    FReadOnlyNotice.Caption :=
      'Nur Lesen; die übrigen Ansichten folgen dieser Auswahl noch nicht.';
    dbgPersonen.Top := FReadOnlyNotice.Top + FReadOnlyNotice.Height + 4;
    dbgPersonen.Height := dbgPersonen.Height - FReadOnlyNotice.Height - 4;
  end;
  FReadOnlyNotice.Caption :=
    'Nur Lesen; die übrigen Ansichten folgen dieser Auswahl noch nicht.';
  dbgPersonen.Anchors := [akLeft, akTop];
  GridWidth := ClientWidth - dbgPersonen.Left * 2;
  GridHeight := ClientHeight - dbgPersonen.Top - dbgPersonen.Left;
  if GridWidth < 1 then GridWidth := 1;
  if GridHeight < 1 then GridHeight := 1;
  dbgPersonen.SetBounds(dbgPersonen.Left, dbgPersonen.Top, GridWidth, GridHeight);
  dbgPersonen.Anchors := [akLeft, akTop, akRight, akBottom];
end;

procedure TAuswahlFrame.BindIndependentSelection(AListSource: TDataSource;
  const AOpenPerson: TAHW52AuswahlPersonOeffnen);
begin
  BindReadOnlySelection(AListSource);
  FOpenPerson := AOpenPerson;
  FIndependentList := True;
  FSortField := 'Name';
  FSortDescending := False;
  dbgPersonen.Hint :=
    'Doppelklick oder Enter öffnet die Person im Bearbeiten-Tab.';
  if FReadOnlyNotice <> nil then
    FReadOnlyNotice.Caption :=
      'Nur Lesen; Doppelklick oder Enter öffnet die Person im Bearbeiten-Tab.';
end;

procedure TAuswahlFrame.UnbindReadOnlySelection;
begin
  if FNumberModule <> nil then FNumberModule.RemoveFreeNotification(Self);
  FNumberModule := nil;
  FOpenPerson := nil;
  FIndependentList := False;
  FSortField := '';
  FSortDescending := False;
  dbgPersonen.DataSource := nil;
  dbgPersonen.Enabled := False;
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
  AModule: TDataModule2);
var
  LabelControl, GivenLabel: TLabel;
  Button, NextButton: TButton;
  RowTop, RowHeight, OldGridTop: Integer;
begin
  if (AModule = nil) or (dbgPersonen.DataSource = nil) then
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

  RowTop := dbgPersonen.Top;
  OldGridTop := RowTop;
  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Self;
  LabelControl.Left := dbgPersonen.Left;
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
  FNumberStatus.Left := dbgPersonen.Left;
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
  LabelControl.SetBounds(dbgPersonen.Left, RowTop + 4, LabelControl.Width,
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
  FNameStatus.SetBounds(dbgPersonen.Left, RowTop + RowHeight + 4,
    ClientWidth - dbgPersonen.Left * 2, RowHeight);
  FNameStatus.Anchors := [akLeft, akTop, akRight];
  dbgPersonen.Top := FNameStatus.Top + FNameStatus.Height + 4;
  dbgPersonen.Height := dbgPersonen.Height - (dbgPersonen.Top - OldGridTop);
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
    ResultCode := FNumberModule.SelectConfiguredPersonName(dbgPersonen.DataSource,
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
  if (Key = VK_RETURN) and (Shift = []) then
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
      dbgPersonen.DataSource, Number);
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
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    SearchPersonNumber(Sender);
  end;
end;

procedure TAuswahlFrame.IndicateReadOnlyDetailsConnected;
begin
  if FReadOnlyNotice <> nil then
  begin
    if FIndependentList then
      FReadOnlyNotice.Caption :=
        'Nur Lesen; Doppelklick oder Enter öffnet die Person im Bearbeiten-Tab.'
    else
      FReadOnlyNotice.Caption :=
        'Nur Lesen; der Details-Tab folgt der Auswahl, weitere Tabs noch nicht.';
  end;
end;

procedure TAuswahlFrame.OpenSelectedPerson;
var
  DataSet: TDataSet;
  Field: TField;
  Number: LongInt;
begin
  if not Assigned(FOpenPerson) then Exit;
  if (dbgPersonen.DataSource = nil) or (dbgPersonen.DataSource.DataSet = nil) then
    Exit;
  DataSet := dbgPersonen.DataSource.DataSet;
  if not DataSet.Active or DataSet.IsEmpty then Exit;
  Field := DataSet.FindField('Nummer');
  if (Field = nil) or Field.IsNull then Exit;
  Number := Field.AsLargeInt;
  if Number > 0 then
    FOpenPerson(Number);
end;

procedure TAuswahlFrame.GridDblClick(Sender: TObject);
begin
  OpenSelectedPerson;
end;

procedure TAuswahlFrame.GridKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    OpenSelectedPerson;
  end;
end;

procedure TAuswahlFrame.GridTitleClick(Column: TColumn);
var
  FieldName: string;
begin
  if not FIndependentList then Exit;
  if (Column = nil) or (Column.FieldName = '') then Exit;
  if FNumberModule = nil then Exit;
  FieldName := Column.FieldName;
  if SameText(FieldName, FSortField) then
    FSortDescending := not FSortDescending
  else
  begin
    FSortField := FieldName;
    FSortDescending := False;
  end;
  try
    FNumberModule.SortConfiguredPersonList(dbgPersonen.DataSource,
      FSortField, FSortDescending);
  except
    { Eine fehlgeschlagene Sortierung laesst die bisherige Reihenfolge stehen. }
  end;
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
  if Shift = [] then ;
  if X = X then ;
  if Y = Y then ;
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
  if FIndependentList and (FNumberModule <> nil) and
     (dbgPersonen.DataSource <> nil) then
  try
    FNumberModule.RefreshConfiguredPersonList(dbgPersonen.DataSource);
  except
    { Die Anzeige bleibt auch bei einem fehlgeschlagenen Abgleich nutzbar. }
  end;
  dbgPersonen.Canvas.Font.Assign(dbgPersonen.Font);
  MinYearWidth := dbgPersonen.Canvas.TextWidth('0000') + 16;
  MinNumberWidth := dbgPersonen.Canvas.TextWidth('2147483647') + 16;
  for I := 0 to dbgPersonen.Columns.Count - 1 do
  begin
    if (dbgPersonen.Columns[I].FieldName = 'Gebjahr') or
       (dbgPersonen.Columns[I].FieldName = 'Taufjahr') or
       (dbgPersonen.Columns[I].FieldName = 'Stjahr') then
      if dbgPersonen.Columns[I].Width < MinYearWidth then
        dbgPersonen.Columns[I].Width := MinYearWidth;
    if (dbgPersonen.Columns[I].FieldName = 'Nummer') and
       (dbgPersonen.Columns[I].Width < MinNumberWidth) then
      dbgPersonen.Columns[I].Width := MinNumberWidth;
  end;
end;

end.
