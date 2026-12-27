unit AHW52RelationshipsFrame;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, Grids, DB,
  AHW52RelationshipsContracts, AHW52RelationshipsViewModel;

type
  TPartnershipDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TAHW52RelationshipsFrame = class(TFrame)
  private
    FLink: TPartnershipDataLink;
    FViewModel: IAHW52RelationshipsViewModel;
    FPartnershipDataSource: TDataSource;
    FDiscardButton: TButton;
    FRows: TAHW52RelationshipRows;
    function GetReadOnlyMode: Boolean;
    procedure ClearRows;
    procedure UpdatePartnerships(Sender: TObject);
    procedure SelectRelationship(ARow: Integer);
    procedure SetPartnershipDataSource(ASource: TDataSource);
    procedure UpdateDetailCombos;
    procedure StoreCombo(ACombo: TComboBox; const AFieldName: string);
    procedure LoadChoices(APlaces: Boolean);
    procedure UpdateWeekday(ALabel: TLabel; const ADay, AMonth, AYear: string);
    procedure DateExit(ALabel: TLabel; ADay: TDBComboBox;
      AMonth, AYear: TDBEdit);
    procedure ShowPendingEditRecovery;
    procedure DiscardButtonClick(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation);
      override;
  public
    destructor Destroy; override;
    procedure BindSelection(ASource, APartnershipDataSource: TDataSource;
      const AViewModel: IAHW52RelationshipsViewModel);
    procedure DiscardPendingChanges;
    property ReadOnlyMode: Boolean read GetReadOnlyMode;
  published
    Shape8: TShape;
    Shape6: TShape;
    Shape7: TShape;
    Label62: TLabel;
    Label36: TLabel;
    Label37: TLabel;
    Label38: TLabel;
    Label54: TLabel;
    Label51: TLabel;
    Label55: TLabel;
    Label56: TLabel;
    Label61: TLabel;
    Label65: TLabel;
    Label66: TLabel;
    Label67: TLabel;
    Label69: TLabel;
    Label71: TLabel;
    Label70: TLabel;
    StringGrid3: TStringGrid;
    DBEdit35: TDBComboBox;
    DBEdit36: TDBEdit;
    DBEdit37: TDBEdit;
    DBEdit38: TDBEdit;
    DBEdit39: TDBComboBox;
    DBEdit41: TDBEdit;
    DBEdit45: TDBEdit;
    DBEdit46: TDBEdit;
    DBComboBox1: TDBComboBox;
    DBEdit61: TDBComboBox;
    DBEdit62: TDBEdit;
    DBEdit63: TDBEdit;
    ComboBox20: TComboBox;
    ComboBox21: TComboBox;
    ComboBox22: TComboBox;
    ComboBox23: TComboBox;
    ComboBox24: TComboBox;
    ComboBox25: TComboBox;
    procedure TabSheet4Enter(Sender: TObject);
    procedure TabSheet4Exit(Sender: TObject);
    procedure TabSheet4Show(Sender: TObject);
    procedure StringGrid3Click(Sender: TObject);
    procedure DBEdit37Exit(Sender: TObject);
    procedure DBEdit45Exit(Sender: TObject);
    procedure DBEdit63Exit(Sender: TObject);
    procedure DBComboBox1Exit(Sender: TObject);
    procedure ComboBox20Exit(Sender: TObject);
    procedure ComboBox11Exit(Sender: TObject);
    procedure PlaceComboEnter(Sender: TObject);
  end;

implementation

{$R *.lfm}

uses SysUtils, Dialogs, DateWeekdayAbbreviation;

procedure TPartnershipDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TPartnershipDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

destructor TAHW52RelationshipsFrame.Destroy;
begin
  SetPartnershipDataSource(nil);
  if FPartnershipDataSource <> nil then
    FPartnershipDataSource.RemoveFreeNotification(Self);
  FPartnershipDataSource := nil;
  FViewModel := nil;
  FreeAndNil(FLink);
  inherited Destroy;
end;

procedure TAHW52RelationshipsFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FPartnershipDataSource) then
  begin
    SetPartnershipDataSource(nil);
    FPartnershipDataSource := nil;
    FViewModel := nil;
    if FDiscardButton <> nil then FDiscardButton.Visible := False;
    ClearRows;
    Label67.Hint := 'Beziehungsdaten nicht verfügbar.';
  end;
end;

procedure TAHW52RelationshipsFrame.ClearRows;
var
  Col, Row: Integer;
begin
  FRows := nil;
  for Row := 0 to StringGrid3.RowCount - 1 do
    for Col := 0 to StringGrid3.ColCount - 1 do
      StringGrid3.Cells[Col, Row] := '';
  StringGrid3.RowCount := 1;
end;

function TAHW52RelationshipsFrame.GetReadOnlyMode: Boolean;
begin
  Result := (FPartnershipDataSource = nil) or
    (FPartnershipDataSource.DataSet = nil) or
    not FPartnershipDataSource.DataSet.Active or
    not FPartnershipDataSource.DataSet.CanModify;
end;

procedure TAHW52RelationshipsFrame.BindSelection(ASource,
  APartnershipDataSource: TDataSource;
  const AViewModel: IAHW52RelationshipsViewModel);
begin
  if (ASource <> nil) and
     ((AViewModel = nil) or (APartnershipDataSource = nil) or
      (ASource.DataSet = nil) or not ASource.DataSet.Active) then
    raise EInvalidOperation.Create('Die Personenauswahl ist nicht verfügbar.');
  if (ASource = nil) and
    ((APartnershipDataSource <> nil) or (AViewModel <> nil)) then
    raise EInvalidOperation.Create('Die Beziehungsansicht kann nicht gebunden werden.');
  if FLink = nil then
  begin
    FLink := TPartnershipDataLink.Create;
    FLink.ReadOnly := True;
    FLink.OnChange := @UpdatePartnerships;
  end;
  FLink.DataSource := nil;
  if FDiscardButton <> nil then FDiscardButton.Visible := False;
  ComboBox20.Items.Clear;
  ComboBox21.Items.Clear;
  ComboBox22.Items.Clear;
  ComboBox23.Items.Clear;
  ComboBox24.Items.Clear;
  ComboBox25.Items.Clear;
  SetPartnershipDataSource(nil);
  if FPartnershipDataSource <> nil then
    FPartnershipDataSource.RemoveFreeNotification(Self);
  FViewModel := nil;
  FPartnershipDataSource := APartnershipDataSource;
  FViewModel := AViewModel;
  SetPartnershipDataSource(APartnershipDataSource);
  if FPartnershipDataSource <> nil then
    FPartnershipDataSource.FreeNotification(Self);
  FLink.DataSource := ASource;
  Label67.Visible := True;
  Label67.AutoSize := False;
  Label67.Left := 59;
  Label67.Top := 17;
  Label67.Width := 600;
  Label67.Height := 33;
  Label67.Transparent := True;
  Label67.Caption := 'Verbindung(en) von :';
  UpdatePartnerships(Self);
  if FViewModel <> nil then LoadChoices(False);
end;

procedure TAHW52RelationshipsFrame.SetPartnershipDataSource(
  ASource: TDataSource);
begin
  DBEdit35.DataSource := ASource;
  DBEdit36.DataSource := ASource;
  DBEdit37.DataSource := ASource;
  DBEdit38.DataSource := ASource;
  DBEdit39.DataSource := ASource;
  DBEdit41.DataSource := ASource;
  DBEdit45.DataSource := ASource;
  DBEdit46.DataSource := ASource;
  DBComboBox1.DataSource := ASource;
  DBEdit61.DataSource := ASource;
  DBEdit62.DataSource := ASource;
  DBEdit63.DataSource := ASource;
end;

procedure TAHW52RelationshipsFrame.UpdateDetailCombos;
var
  DataSet: TDataSet;
  CanEdit: Boolean;

  function FieldText(const AName: string): string;
  var
    Field: TField;
  begin
    Field := DataSet.FindField(AName);
    if (Field = nil) or Field.IsNull then Exit('');
    Result := Field.AsString;
  end;
begin
  CanEdit := not GetReadOnlyMode;
  ComboBox20.Enabled := CanEdit;
  ComboBox21.Enabled := CanEdit;
  ComboBox22.Enabled := CanEdit;
  ComboBox23.Enabled := CanEdit;
  ComboBox24.Enabled := CanEdit;
  ComboBox25.Enabled := CanEdit;
  if (FPartnershipDataSource = nil) or
    (FPartnershipDataSource.DataSet = nil) or
    not FPartnershipDataSource.DataSet.Active or
    FPartnershipDataSource.DataSet.IsEmpty then
  begin
    ComboBox20.Text := '';
    ComboBox21.Text := '';
    ComboBox22.Text := '';
    ComboBox23.Text := '';
    ComboBox24.Text := '';
    ComboBox25.Text := '';
    UpdateWeekday(Label69, '', '', '');
    UpdateWeekday(Label70, '', '', '');
    UpdateWeekday(Label71, '', '', '');
    Exit;
  end;
  DataSet := FPartnershipDataSource.DataSet;
  ComboBox20.Text := FieldText('Hort');
  ComboBox21.Text := FieldText('Saort');
  ComboBox22.Text := FieldText('Schort');
  ComboBox23.Text := FieldText('Hqu');
  ComboBox24.Text := FieldText('Saqu');
  ComboBox25.Text := FieldText('Schqu');
  UpdateWeekday(Label69, FieldText('Htag'), FieldText('Hmonat'), FieldText('Hjahr'));
  UpdateWeekday(Label70, FieldText('Satag'), FieldText('Samonat'), FieldText('Sajahr'));
  UpdateWeekday(Label71, FieldText('Schtag'), FieldText('Schmonat'), FieldText('Schjahr'));
end;

procedure TAHW52RelationshipsFrame.UpdateWeekday(ALabel: TLabel;
  const ADay, AMonth, AYear: string);
begin
  ALabel.Caption := ResolveDateWeekdayAbbreviation(
    ADay + '.' + AMonth + '.' + AYear);
  ALabel.Visible := ALabel.Caption <> '';
end;

procedure TAHW52RelationshipsFrame.DateExit(ALabel: TLabel;
  ADay: TDBComboBox; AMonth, AYear: TDBEdit);
var
  MessageText: string;
begin
  UpdateWeekday(ALabel, ADay.Text, AMonth.Text, AYear.Text);
  MessageText := DateValidationMessage(ADay.Text, AMonth.Text, AYear.Text);
  if MessageText <> '' then ShowMessage(MessageText);
end;

procedure TAHW52RelationshipsFrame.UpdatePartnerships(Sender: TObject);
var
  Status: TAHW52RelationshipsStatus;
  Rows: TAHW52RelationshipRows;
  I: Integer;
  PersonDataSet: TDataSet;
begin
  ClearRows;
  Label67.Hint := '';
  if (FLink = nil) or (FLink.DataSource = nil) then
  begin
    Label67.Caption := 'Verbindung(en) von :';
    Label67.Hint := 'Personenauswahl nicht verfügbar.';
    UpdateDetailCombos;
    Exit;
  end;
  PersonDataSet := FLink.DataSource.DataSet;
  if (PersonDataSet <> nil) and PersonDataSet.Active and
    not PersonDataSet.IsEmpty then
    Label67.Caption := 'Verbindung(en) von : ' +
      Trim(PersonDataSet.FieldByName('Name').AsString + ' ' +
        PersonDataSet.FieldByName('Vornamen').AsString)
  else
    Label67.Caption := 'Verbindung(en) von :';
  if FViewModel = nil then Exit;
  try
    FViewModel.Refresh;
    if FDiscardButton <> nil then FDiscardButton.Visible := False;
    Status := FViewModel.Status;
    Rows := FViewModel.Rows;
    case Status of
      arsNoPerson: Label67.Hint := 'Keine Person ausgewählt.';
      arsInvalidPerson: Label67.Hint := 'Ungültige Personennummer.';
      arsAmbiguousPerson: Label67.Hint := 'Personennummer nicht eindeutig verfügbar.';
      arsInvalidTable: Label67.Hint := 'Partnerschaftsdaten sind ungültig.';
      arsAvailable:
        begin
          if Length(Rows) > 0 then
            StringGrid3.RowCount := Length(Rows)
          else
            StringGrid3.RowCount := 1;
          for I := 0 to High(Rows) do
          begin
            if Rows[I].PartnerNumber > 0 then
            begin
              StringGrid3.Cells[0, I] :=
                Format('%6s', [IntToStr(Rows[I].PartnerNumber)]);
              StringGrid3.Cells[1, I] := Trim(Rows[I].Surname + ' ' + Rows[I].GivenNames);
              StringGrid3.Cells[2, I] := Rows[I].BirthDisplay;
              StringGrid3.Cells[3, I] := Rows[I].DeathDisplay;
            end;
            StringGrid3.Cells[4, I] := Rows[I].RelationshipDisplay;
          end;
          FRows := Rows;
          if Length(FRows) > 0 then
            SelectRelationship(0)
          else
          begin
            Label67.Hint := 'Keine Partnerschaften ermittelt.';
            UpdateDetailCombos;
          end;
        end;
      else Label67.Hint := 'Personenauswahl nicht verfügbar.';
    end;
    if Status <> arsAvailable then UpdateDetailCombos;
  except
    on E: Exception do
    begin
      ClearRows;
      UpdateDetailCombos;
      Label67.Hint := 'Partnerschaftsanzeige fehlgeschlagen: ' + E.Message;
      Label67.Caption := Label67.Hint;
      ShowPendingEditRecovery;
    end;
  end;
end;

procedure TAHW52RelationshipsFrame.SelectRelationship(ARow: Integer);
begin
  if (FViewModel = nil) or (ARow < 0) or (ARow >= Length(FRows)) then
    Exit;
  try
    if not FViewModel.SelectRelationship(ARow) then
    begin
      Label67.Hint := 'Die Beziehung konnte nicht ausgewählt werden.';
      UpdateDetailCombos;
      Exit;
    end;
  except
    ShowPendingEditRecovery;
    raise;
  end;
  if FDiscardButton <> nil then FDiscardButton.Visible := False;
  Label67.Hint := '';
  UpdateDetailCombos;
end;

procedure TAHW52RelationshipsFrame.ShowPendingEditRecovery;
var
  DataSet: TDataSet;
begin
  if FPartnershipDataSource = nil then Exit;
  DataSet := FPartnershipDataSource.DataSet;
  if (DataSet = nil) or not (DataSet.State in [dsEdit, dsInsert]) then Exit;
  if FDiscardButton = nil then
  begin
    FDiscardButton := TButton.Create(Self);
    FDiscardButton.Name := 'DiscardRelationshipChangesButton';
    FDiscardButton.Parent := Self;
    FDiscardButton.SetBounds(711, 110, 240, 32);
    FDiscardButton.Caption := 'Änderungen verwerfen';
    FDiscardButton.OnClick := @DiscardButtonClick;
  end;
  FDiscardButton.Visible := True;
end;

procedure TAHW52RelationshipsFrame.DiscardButtonClick(Sender: TObject);
begin
  if MessageDlg('Beziehungsänderungen',
    'Ungespeicherte Beziehungsänderungen verwerfen?', mtConfirmation,
    [mbYes, mbNo], 0) = mrYes then
    DiscardPendingChanges;
end;

procedure TAHW52RelationshipsFrame.DiscardPendingChanges;
var
  DataSet: TDataSet;
begin
  if FPartnershipDataSource = nil then Exit;
  DataSet := FPartnershipDataSource.DataSet;
  if (DataSet = nil) or not (DataSet.State in [dsEdit, dsInsert]) then Exit;
  DataSet.Cancel;
  if FDiscardButton <> nil then FDiscardButton.Visible := False;
  UpdatePartnerships(Self);
end;

procedure TAHW52RelationshipsFrame.TabSheet4Enter(Sender: TObject);
begin
  if FLink <> nil then UpdatePartnerships(Self);
end;

procedure TAHW52RelationshipsFrame.TabSheet4Exit(Sender: TObject);
begin
  if (FPartnershipDataSource <> nil) and
    (FPartnershipDataSource.DataSet <> nil) and
    FPartnershipDataSource.DataSet.Active then
    try
      FPartnershipDataSource.DataSet.CheckBrowseMode;
      if FDiscardButton <> nil then FDiscardButton.Visible := False;
    except
      ShowPendingEditRecovery;
      raise;
    end;
end;

procedure TAHW52RelationshipsFrame.TabSheet4Show(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.StringGrid3Click(Sender: TObject);
begin
  if (Sender = StringGrid3) and (StringGrid3.Row >= 0) and
    (StringGrid3.Row < Length(FRows)) and
    (FRows[StringGrid3.Row].PartnerNumber > 0) then
    SelectRelationship(StringGrid3.Row);
end;

procedure TAHW52RelationshipsFrame.DBEdit37Exit(Sender: TObject);
begin
  DateExit(Label69, DBEdit35, DBEdit36, DBEdit37);
end;

procedure TAHW52RelationshipsFrame.DBEdit45Exit(Sender: TObject);
begin
  DateExit(Label70, DBEdit39, DBEdit41, DBEdit45);
end;

procedure TAHW52RelationshipsFrame.DBEdit63Exit(Sender: TObject);
begin
  DateExit(Label71, DBEdit61, DBEdit62, DBEdit63);
end;

procedure TAHW52RelationshipsFrame.DBComboBox1Exit(Sender: TObject);
var
  Field: TField;
  Normalized: string;
begin
  if GetReadOnlyMode then Exit;
  Field := DBComboBox1.Field;
  if (Field = nil) or
    not NormalizeRelationshipKind(Field.AsString, Normalized) then Exit;
  Field.DataSet.Edit;
  Field.AsString := Normalized;
  try
    Field.DataSet.Post;
    if FDiscardButton <> nil then FDiscardButton.Visible := False;
  except
    ShowPendingEditRecovery;
    raise;
  end;
end;

procedure TAHW52RelationshipsFrame.ComboBox20Exit(Sender: TObject);
begin
  if Sender = ComboBox20 then StoreCombo(ComboBox20, 'Hort')
  else if Sender = ComboBox21 then StoreCombo(ComboBox21, 'Saort')
  else if Sender = ComboBox22 then StoreCombo(ComboBox22, 'Schort');
end;

procedure TAHW52RelationshipsFrame.PlaceComboEnter(Sender: TObject);
begin
  if FViewModel <> nil then LoadChoices(True);
end;

procedure TAHW52RelationshipsFrame.LoadChoices(APlaces: Boolean);
var
  Values: TStringList;

  procedure Apply(ACombo: TComboBox);
  var
    OldText: string;
  begin
    OldText := ACombo.Text;
    ACombo.Items.Assign(Values);
    ACombo.Text := OldText;
    ACombo.Hint := '';
    ACombo.ShowHint := False;
  end;

  procedure SetError(ACombo: TComboBox; const AText: string);
  begin
    ACombo.Hint := AText;
    ACombo.ShowHint := True;
  end;
begin
  Values := TStringList.Create;
  try
    try
      if APlaces then FViewModel.ReadPlaces(Values)
      else FViewModel.ReadSources(Values);
      if APlaces then
      begin
        Apply(ComboBox20);
        Apply(ComboBox21);
        Apply(ComboBox22);
      end
      else
      begin
        Apply(ComboBox23);
        Apply(ComboBox24);
        Apply(ComboBox25);
      end;
    except
      on E: Exception do
      begin
        if APlaces then
        begin
          SetError(ComboBox20, 'Ortsliste nicht verfügbar: ' + E.Message);
          SetError(ComboBox21, ComboBox20.Hint);
          SetError(ComboBox22, ComboBox20.Hint);
        end
        else
        begin
          SetError(ComboBox23, 'Quellenliste nicht verfügbar: ' + E.Message);
          SetError(ComboBox24, ComboBox23.Hint);
          SetError(ComboBox25, ComboBox23.Hint);
        end;
      end;
    end;
  finally
    Values.Free;
  end;
end;

procedure TAHW52RelationshipsFrame.ComboBox11Exit(Sender: TObject);
begin
  if GetReadOnlyMode then Exit;
  try
    if Sender = ComboBox23 then StoreCombo(ComboBox23, 'Hqu')
    else if Sender = ComboBox24 then StoreCombo(ComboBox24, 'Saqu')
    else if Sender = ComboBox25 then StoreCombo(ComboBox25, 'Schqu')
    else Exit;
    FPartnershipDataSource.DataSet.CheckBrowseMode;
    if FDiscardButton <> nil then FDiscardButton.Visible := False;
    LoadChoices(False);
  except
    ShowPendingEditRecovery;
    raise;
  end;
end;

procedure TAHW52RelationshipsFrame.StoreCombo(ACombo: TComboBox;
  const AFieldName: string);
var
  DataSet: TDataSet;
  Field: TField;
begin
  if GetReadOnlyMode or (ACombo = nil) then Exit;
  DataSet := FPartnershipDataSource.DataSet;
  Field := DataSet.FieldByName(AFieldName);
  if Field.AsUTF8String = ACombo.Text then Exit;
  DataSet.Edit;
  Field.AsUTF8String := ACombo.Text;
end;

end.
