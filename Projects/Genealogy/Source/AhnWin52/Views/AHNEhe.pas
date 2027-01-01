unit AHNEhe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, Grids, DB,
  AHW52RelationshipsContracts, AHW52RelationshipsViewModel, AHNTextHint,
  AHNCodeCombo, AHNVirtuelleEditoren, AHNPersonenReferenzEdit;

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

  TEheFrame = class(TFrame)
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
    procedure PostCombo(ACombo: TComboBox; const AFieldName: string;
      ARefreshSources: Boolean);
    procedure LoadChoices(APlaces: Boolean);
    procedure InvalidateDerivedCaches;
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
    dscEhe: TDataSource;
    dscFamilienname: TDataSource;
    shpFamiliennameWarnung: TShape;
    shpWert8: TShape;
    shpWert6: TShape;
    shpWert7: TShape;
    lblArtderVerbindung: TLabel;
    lblKirche: TLabel;
    lblHeirat: TLabel;
    lblTrauzeugen: TLabel;
    lblQuelle: TLabel;
    lblStandesamt: TLabel;
    lblHeirat2: TLabel;
    lblTrauzeugen2: TLabel;
    lblQuelle2: TLabel;
    lblScheidungTrennung: TLabel;
    lblQuelle3: TLabel;
    lblWert67: TLabel;
    lblFamilienname: TLabel;
    lblWochentagKirchlich: TLabel;
    lblWochentagTrennung: TLabel;
    lblWochentagStandesamt: TLabel;
    grdPartner: TStringGrid;
    dbeHtag: TDatumTagComboBox;
    dbeHmonat: TTextHintDBEdit;
    dbeHjahr: TTextHintDBEdit;
    dbeTrauz: TPersonenReferenzEdit;
    dbeSatag: TDatumTagComboBox;
    dbeSamonat: TTextHintDBEdit;
    dbeSajahr: TTextHintDBEdit;
    dbeSatrauz: TPersonenReferenzEdit;
    dbeFamilienname: TPersonenFamiliennameEdit;
    dbcVerbind: TDBComboBox;
    dbeSchtag: TDatumTagComboBox;
    dbeSchmonat: TTextHintDBEdit;
    dbeSchjahr: TTextHintDBEdit;
    cmbWert20: TComboBox;
    cmbWert21: TComboBox;
    cmbWert22: TComboBox;
    cmbWert23: TComboBox;
    cmbWert24: TComboBox;
    cmbWert25: TComboBox;
    procedure TabSheet4Enter(Sender: TObject);
    procedure TabSheet4Exit(Sender: TObject);
    procedure TabSheet4Show(Sender: TObject);
    procedure grdPartnerClick(Sender: TObject);
    procedure HjahrExit(Sender: TObject);
    procedure SajahrExit(Sender: TObject);
    procedure SchjahrExit(Sender: TObject);
    procedure VerbindExit(Sender: TObject);
    procedure HeiratsortExit(Sender: TObject);
    procedure StandesamtortExit(Sender: TObject);
    procedure ScheidungsortExit(Sender: TObject);
    procedure HeiratsquelleExit(Sender: TObject);
    procedure StandesamtsquelleExit(Sender: TObject);
    procedure ScheidungsquelleExit(Sender: TObject);
    procedure OrtsfeldBetreten(Sender: TObject);
  end;

implementation

{$R *.lfm}
{$WARN 5024 OFF}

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

destructor TEheFrame.Destroy;
begin
  SetPartnershipDataSource(nil);
  if FPartnershipDataSource <> nil then
    FPartnershipDataSource.RemoveFreeNotification(Self);
  FPartnershipDataSource := nil;
  FViewModel := nil;
  FreeAndNil(FLink);
  inherited Destroy;
end;

procedure TEheFrame.Notification(AComponent: TComponent;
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
    lblWert67.Hint := 'Beziehungsdaten nicht verfügbar.';
  end;
end;

procedure TEheFrame.ClearRows;
var
  Col, Row: Integer;
begin
  FRows := nil;
  for Row := 0 to grdPartner.RowCount - 1 do
    for Col := 0 to grdPartner.ColCount - 1 do
      grdPartner.Cells[Col, Row] := '';
  grdPartner.RowCount := 1;
end;

function TEheFrame.GetReadOnlyMode: Boolean;
begin
  Result := (FPartnershipDataSource = nil) or
    (FPartnershipDataSource.DataSet = nil) or
    not FPartnershipDataSource.DataSet.Active or
    not FPartnershipDataSource.DataSet.CanModify;
end;

procedure TEheFrame.BindSelection(ASource,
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
  FLink.OnChange := nil;
  try
    FLink.DataSource := nil;
    if FDiscardButton <> nil then FDiscardButton.Visible := False;
    cmbWert20.Items.Clear;
    cmbWert21.Items.Clear;
    cmbWert22.Items.Clear;
    cmbWert23.Items.Clear;
    cmbWert24.Items.Clear;
    cmbWert25.Items.Clear;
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
    if (ASource = nil) or (ASource.DataSet = nil) or
       not ASource.DataSet.Active or
       (ASource.DataSet.FindField('Namex') = nil) then
      dscFamilienname.DataSet := nil
    else
      dscFamilienname.DataSet := ASource.DataSet;
    lblWert67.Visible := True;
    lblWert67.AutoSize := False;
    lblWert67.Left := 59;
    lblWert67.Top := 17;
    lblWert67.Width := 600;
    lblWert67.Height := 33;
    lblWert67.Transparent := True;
    lblWert67.Caption := 'Verbindung(en) von :';
  finally
    FLink.OnChange := @UpdatePartnerships;
  end;
  UpdatePartnerships(Self);
  if FViewModel <> nil then LoadChoices(False);
end;

procedure TEheFrame.SetPartnershipDataSource(
  ASource: TDataSource);
begin
  if ASource = nil then
    dscEhe.DataSet := nil
  else
    dscEhe.DataSet := ASource.DataSet;
  dbeHtag.DataSource := dscEhe;
  dbeHmonat.DataSource := dscEhe;
  dbeHjahr.DataSource := dscEhe;
  dbeTrauz.DataSource := dscEhe;
  dbeSatag.DataSource := dscEhe;
  dbeSamonat.DataSource := dscEhe;
  dbeSajahr.DataSource := dscEhe;
  dbeSatrauz.DataSource := dscEhe;
  dbcVerbind.DataSource := dscEhe;
  dbeSchtag.DataSource := dscEhe;
  dbeSchmonat.DataSource := dscEhe;
  dbeSchjahr.DataSource := dscEhe;
end;

procedure TEheFrame.UpdateDetailCombos;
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
  cmbWert20.Enabled := CanEdit;
  cmbWert21.Enabled := CanEdit;
  cmbWert22.Enabled := CanEdit;
  cmbWert23.Enabled := CanEdit;
  cmbWert24.Enabled := CanEdit;
  cmbWert25.Enabled := CanEdit;
  if (FPartnershipDataSource = nil) or
    (FPartnershipDataSource.DataSet = nil) or
    not FPartnershipDataSource.DataSet.Active or
    FPartnershipDataSource.DataSet.IsEmpty then
  begin
    cmbWert20.Text := '';
    cmbWert21.Text := '';
    cmbWert22.Text := '';
    cmbWert23.Text := '';
    cmbWert24.Text := '';
    cmbWert25.Text := '';
    UpdateWeekday(lblWochentagKirchlich, '', '', '');
    UpdateWeekday(lblWochentagStandesamt, '', '', '');
    UpdateWeekday(lblWochentagTrennung, '', '', '');
    Exit;
  end;
  DataSet := FPartnershipDataSource.DataSet;
  cmbWert20.Text := FieldText('Hort');
  cmbWert21.Text := FieldText('Saort');
  cmbWert22.Text := FieldText('Schort');
  cmbWert23.Text := FieldText('Hqu');
  cmbWert24.Text := FieldText('Saqu');
  cmbWert25.Text := FieldText('Schqu');
  UpdateWeekday(lblWochentagKirchlich, FieldText('Htag'), FieldText('Hmonat'), FieldText('Hjahr'));
  UpdateWeekday(lblWochentagStandesamt, FieldText('Satag'), FieldText('Samonat'), FieldText('Sajahr'));
  UpdateWeekday(lblWochentagTrennung, FieldText('Schtag'), FieldText('Schmonat'), FieldText('Schjahr'));
end;

procedure TEheFrame.UpdateWeekday(ALabel: TLabel;
  const ADay, AMonth, AYear: string);
begin
  ALabel.Caption := ResolveDateWeekdayAbbreviation(
    ADay + '.' + AMonth + '.' + AYear);
  ALabel.Visible := ALabel.Caption <> '';
end;

procedure TEheFrame.DateExit(ALabel: TLabel;
  ADay: TDBComboBox; AMonth, AYear: TDBEdit);
var
  MessageText: string;
begin
  UpdateWeekday(ALabel, ADay.Text, AMonth.Text, AYear.Text);
  MessageText := DateValidationMessage(ADay.Text, AMonth.Text, AYear.Text);
  if MessageText <> '' then ShowMessage(MessageText);
end;

procedure TEheFrame.UpdatePartnerships(Sender: TObject);
var
  Status: TAHW52RelationshipsStatus;
  Rows: TAHW52RelationshipRows;
  I: Integer;
  PersonDataSet: TDataSet;
begin
  ClearRows;
  lblWert67.Hint := '';
  if (FLink = nil) or (FLink.DataSource = nil) then
  begin
    lblWert67.Caption := 'Verbindung(en) von :';
    lblWert67.Hint := 'Personenauswahl nicht verfügbar.';
    UpdateDetailCombos;
    Exit;
  end;
  PersonDataSet := FLink.DataSource.DataSet;
  if (PersonDataSet <> nil) and PersonDataSet.Active and
    not PersonDataSet.IsEmpty then
    lblWert67.Caption := 'Verbindung(en) von : ' +
      Trim(PersonDataSet.FieldByName('Name').AsString + ' ' +
        PersonDataSet.FieldByName('Vornamen').AsString)
  else
    lblWert67.Caption := 'Verbindung(en) von :';
  if FViewModel = nil then Exit;
  try
    FViewModel.Refresh;
    if FDiscardButton <> nil then FDiscardButton.Visible := False;
    Status := FViewModel.Status;
    Rows := FViewModel.Rows;
    case Status of
      arsNoPerson: lblWert67.Hint := 'Keine Person ausgewählt.';
      arsInvalidPerson: lblWert67.Hint := 'Ungültige Personennummer.';
      arsAmbiguousPerson: lblWert67.Hint := 'Personennummer nicht eindeutig verfügbar.';
      arsInvalidTable: lblWert67.Hint := 'Partnerschaftsdaten sind ungültig.';
      arsAvailable:
        begin
          if Length(Rows) > 0 then
            grdPartner.RowCount := Length(Rows)
          else
            grdPartner.RowCount := 1;
          for I := 0 to High(Rows) do
          begin
            if Rows[I].PartnerNumber > 0 then
            begin
              grdPartner.Cells[0, I] :=
                Format('%6s', [IntToStr(Rows[I].PartnerNumber)]);
              grdPartner.Cells[1, I] := Rows[I].Personenname;
              grdPartner.Cells[2, I] := Rows[I].BirthDisplay;
              grdPartner.Cells[3, I] := Rows[I].DeathDisplay;
            end;
            grdPartner.Cells[4, I] := Rows[I].RelationshipDisplay;
          end;
          FRows := Rows;
          if Length(FRows) > 0 then
            SelectRelationship(0)
          else
          begin
            lblWert67.Hint := 'Keine Partnerschaften ermittelt.';
            UpdateDetailCombos;
          end;
        end;
      else lblWert67.Hint := 'Personenauswahl nicht verfügbar.';
    end;
    if Status <> arsAvailable then UpdateDetailCombos;
  except
    on E: Exception do
    begin
      ClearRows;
      UpdateDetailCombos;
      lblWert67.Hint := 'Partnerschaftsanzeige fehlgeschlagen: ' + E.Message;
      lblWert67.Caption := lblWert67.Hint;
      ShowPendingEditRecovery;
    end;
  end;
end;

procedure TEheFrame.SelectRelationship(ARow: Integer);
begin
  if (FViewModel = nil) or (ARow < 0) or (ARow >= Length(FRows)) then
    Exit;
  try
    if not FViewModel.SelectRelationship(ARow) then
    begin
      lblWert67.Hint := 'Die Beziehung konnte nicht ausgewählt werden.';
      UpdateDetailCombos;
      Exit;
    end;
  except
    ShowPendingEditRecovery;
    raise;
  end;
  if FDiscardButton <> nil then FDiscardButton.Visible := False;
  lblWert67.Hint := '';
  UpdateDetailCombos;
end;

procedure TEheFrame.ShowPendingEditRecovery;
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

procedure TEheFrame.DiscardButtonClick(Sender: TObject);
begin
  if MessageDlg('Beziehungsänderungen',
    'Ungespeicherte Beziehungsänderungen verwerfen?', mtConfirmation,
    [mbYes, mbNo], 0) = mrYes then
    DiscardPendingChanges;
end;

procedure TEheFrame.DiscardPendingChanges;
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

procedure TEheFrame.InvalidateDerivedCaches;
var
  Control: IAHW52RelationshipsCacheControl;
begin
  if Supports(FViewModel, IAHW52RelationshipsCacheControl, Control) then
    Control.InvalidateDerivedCaches;
end;

procedure TEheFrame.TabSheet4Enter(Sender: TObject);
begin
  InvalidateDerivedCaches;
  if FLink <> nil then UpdatePartnerships(Self);
end;

procedure TEheFrame.TabSheet4Exit(Sender: TObject);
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

procedure TEheFrame.TabSheet4Show(Sender: TObject);
begin
end;

procedure TEheFrame.grdPartnerClick(Sender: TObject);
begin
  if (Sender = grdPartner) and (grdPartner.Row >= 0) and
    (grdPartner.Row < Length(FRows)) and
    (FRows[grdPartner.Row].PartnerNumber > 0) then
    SelectRelationship(grdPartner.Row);
end;

procedure TEheFrame.HjahrExit(Sender: TObject);
begin
  DateExit(lblWochentagKirchlich, dbeHtag, dbeHmonat, dbeHjahr);
end;

procedure TEheFrame.SajahrExit(Sender: TObject);
begin
  DateExit(lblWochentagStandesamt, dbeSatag, dbeSamonat, dbeSajahr);
end;

procedure TEheFrame.SchjahrExit(Sender: TObject);
begin
  DateExit(lblWochentagTrennung, dbeSchtag, dbeSchmonat, dbeSchjahr);
end;

procedure TEheFrame.VerbindExit(Sender: TObject);
var
  Field: TField;
  Normalized: string;
begin
  if GetReadOnlyMode then Exit;
  Field := dbcVerbind.Field;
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

procedure TEheFrame.HeiratsortExit(Sender: TObject);
begin
  PostCombo(cmbWert20, 'Hort', False);
end;

procedure TEheFrame.StandesamtortExit(Sender: TObject);
begin
  PostCombo(cmbWert21, 'Saort', False);
end;

procedure TEheFrame.ScheidungsortExit(Sender: TObject);
begin
  PostCombo(cmbWert22, 'Schort', False);
end;

procedure TEheFrame.OrtsfeldBetreten(Sender: TObject);
begin
  if FViewModel <> nil then LoadChoices(True);
end;

procedure TEheFrame.LoadChoices(APlaces: Boolean);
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
        Apply(cmbWert20);
        Apply(cmbWert21);
        Apply(cmbWert22);
      end
      else
      begin
        Apply(cmbWert23);
        Apply(cmbWert24);
        Apply(cmbWert25);
      end;
    except
      on E: Exception do
      begin
        if APlaces then
        begin
          SetError(cmbWert20, string('Ortsliste nicht verfügbar: ') + E.Message);
          SetError(cmbWert21, cmbWert20.Hint);
          SetError(cmbWert22, cmbWert20.Hint);
        end
        else
        begin
          SetError(cmbWert23, string('Quellenliste nicht verfügbar: ') + E.Message);
          SetError(cmbWert24, cmbWert23.Hint);
          SetError(cmbWert25, cmbWert23.Hint);
        end;
      end;
    end;
  finally
    Values.Free;
  end;
end;

procedure TEheFrame.HeiratsquelleExit(Sender: TObject);
begin
  PostCombo(cmbWert23, 'Hqu', True);
end;

procedure TEheFrame.StandesamtsquelleExit(Sender: TObject);
begin
  PostCombo(cmbWert24, 'Saqu', True);
end;

procedure TEheFrame.ScheidungsquelleExit(Sender: TObject);
begin
  PostCombo(cmbWert25, 'Schqu', True);
end;

procedure TEheFrame.PostCombo(ACombo: TComboBox;
  const AFieldName: string; ARefreshSources: Boolean);
begin
  if GetReadOnlyMode then Exit;
  try
    StoreCombo(ACombo, AFieldName);
    FPartnershipDataSource.DataSet.CheckBrowseMode;
    if FDiscardButton <> nil then FDiscardButton.Visible := False;
    if ARefreshSources then LoadChoices(False);
  except
    ShowPendingEditRecovery;
    raise;
  end;
end;

procedure TEheFrame.StoreCombo(ACombo: TComboBox;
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
