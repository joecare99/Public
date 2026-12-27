unit AHNDetails;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, DB,
  GenealogyDataModuleAccess, GenealogyDataModule, AHW52FrameControlState,
  AHNTextHint, AHNCodeCombo;

type
  TPersonDetailsDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TDetailsFrame = class(TFrame)
  published
    Label35: TLabel;
    Label41: TLabel;
    Label63: TLabel;
    Label29: TLabel;
    Label30: TLabel;
    Label31: TLabel;
    Label32: TLabel;
    Label52: TLabel;
    Label33: TLabel;
    Label34: TLabel;
    Label39: TLabel;
    Label40: TLabel;
    Label42: TLabel;
    Label43: TLabel;
    Label60: TLabel;
    Label59: TLabel;
    Label58: TLabel;
    Label57: TLabel;
    Label50: TLabel;
    Label44: TLabel;
    Label45: TLabel;
    Label46: TLabel;
    Label47: TLabel;
    Label49: TLabel;
    Label48: TLabel;
    Shape4: TShape;
    Shape5: TShape;
    DBText2: TDBText;
    Label68: TLabel;
    Label53: TLabel;
    Label99: TLabel;
    Edit32: TEdit;
    DBEdit25: TTextHintDBEdit;
    dbeBegtag: TDatumTagComboBox;
    DBEdit56: TTextHintDBEdit;
    DBEdit55: TTextHintDBEdit;
    DBEdit60: TTextHintDBEdit;
    DBEdit52: TTextHintDBEdit;
    DBEdit51: TTextHintDBEdit;
    dbeSttag: TDatumTagComboBox;
    DBEdit59: TTextHintDBEdit;
    dbeTauftag: TDatumTagComboBox;
    DBEdit48: TTextHintDBEdit;
    DBEdit47: TTextHintDBEdit;
    DBEdit44: TTextHintDBEdit;
    DBEdit43: TTextHintDBEdit;
    dbeGebtag: TDatumTagComboBox;
    DBEdit26: TTextHintDBEdit;
    dbeGeschlecht: TGeschlechtComboBox;
    dbcReligion: TReligionComboBox;
    DBCheckBox2: TDBCheckBox;
    DBEdit31: TTextHintDBEdit;
    Edit4: TEdit;
    Edit30: TEdit;
    Edit15: TEdit;
    Panel1: TPanel;
    Label64: TLabel;
    ComboBox5: TComboBox;
    DBEdit32: TTextHintDBEdit;
    DBEdit33: TTextHintDBEdit;
    ComboBox1: TComboBox;
    ComboBox10: TDBComboBox;
    ComboBox11: TComboBox;
    ComboBox12: TComboBox;
    ComboBox13: TComboBox;
    ComboBox14: TComboBox;
    ComboBox15: TComboBox;
    ComboBox16: TDBComboBox;
    ComboBox17: TDBComboBox;
    ComboBox18: TDBComboBox;
    ComboBox19: TDBComboBox;
    DBEdit19: TTextHintDBEdit;
    procedure TabSheet3Enter(Sender: TObject);
    procedure TabSheet3Exit(Sender: TObject);
    procedure DBEdit55Exit(Sender: TObject);
    procedure DBEdit52Exit(Sender: TObject);
    procedure DBEdit47Exit(Sender: TObject);
    procedure DBEdit44Exit(Sender: TObject);
    procedure DBEdit40Exit(Sender: TObject);
    procedure DBComboBox7Exit(Sender: TObject);
    procedure ComboBox5Change(Sender: TObject);
    procedure ComboBox5Exit(Sender: TObject);
    procedure DBEdit32Exit(Sender: TObject);
    procedure DBEdit33Exit(Sender: TObject);
    procedure ComboBox1Exit(Sender: TObject);
    procedure ComboBox1KeyPress(Sender: TObject; var Key: Char);
    procedure ComboBox10Exit(Sender: TObject);
    procedure ComboBox11Exit(Sender: TObject);
    procedure ComboBox12Exit(Sender: TObject);
    procedure ComboBox13Exit(Sender: TObject);
    procedure ComboBox14Exit(Sender: TObject);
    procedure ComboBox15Exit(Sender: TObject);
    procedure ComboBox16Exit(Sender: TObject);
    procedure ComboBox17Exit(Sender: TObject);
    procedure ComboBox18Exit(Sender: TObject);
    procedure ComboBox19Exit(Sender: TObject);
    procedure DBEdit19Exit(Sender: TObject);
  private
    FReadOnlyDetails: TMemo;
    FReadOnlyControlState: TFrameControlState;
    FDetailsLink: TPersonDetailsDataLink;
    FPersonSource: TDataSource;
    FPersonLink: TPersonDetailsDataLink;
    FParentModule: TGenealogyDataModule;
    FGenealogyDataModule: IGenealogyDataModule;
    FParentStatus: TLabel;
    FEditNameButton: TButton;
    FOnEditName: TNotifyEvent;
    FNameEdit, FTitleEdit: TEdit;
    FTitleLabel: TLabel;
    FVisualControls: array of TControl;
    FVisualsReady: Boolean;
    procedure SetupReadOnlyVisuals;
    procedure SetReadOnlyVisualsVisible(AVisible: Boolean);
    procedure ConfigureReadOnlyDetailFields(ASource: TDataSource);
    procedure UpdateReadOnlyDetailVisuals;
    procedure UpdatePersonEditability(Sender: TObject);
    procedure UpdateReadOnlyDetails(Sender: TObject);
    procedure SelectFather(Sender: TObject);
    procedure SelectMother(Sender: TObject);
    procedure SelectParent(AParent: TConfiguredParentKind);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure SetGenealogyDataModule(
      const ADataModule: IGenealogyDataModule);
    procedure BindePersonenDaten(ADataSet: TDataSet);
    procedure BindReadOnlySelection(ASource: TDataSource);
    procedure BindParentNavigation(AModule: TGenealogyDataModule);
    procedure SetEditNameAction(AAction: TNotifyEvent);
  end;

implementation

{$R *.lfm}

function DetailHasField(ADataSet: TDataSet; const AFieldName: string): Boolean;
begin
  Result := (ADataSet <> nil) and ADataSet.Active and
    (ADataSet.FindField(AFieldName) <> nil);
end;

function DetailFieldText(ADataSet: TDataSet; const AFieldName: string): string;
var
  Field: TField;
  I: Integer;
begin
  Result := '';
  if not DetailHasField(ADataSet, AFieldName) then Exit;
  Field := ADataSet.FindField(AFieldName);
  if Field.IsNull then Exit;
  if not (Field.DataType in [ftString, ftFixedChar, ftWideString,
    ftFixedWideChar, ftSmallint, ftInteger, ftWord, ftAutoInc, ftLargeint]) then
    Exit;
  Result := TrimRight(Field.AsString);
  if (Field is TStringField) and (TStringField(Field).CodePage <> CP_UTF8) then
    for I := 1 to Length(Result) do
      if Ord(Result[I]) > 127 then
      begin
        Result := '(Zeichenkodierung nicht unterstützt)';
        Break;
      end;
end;

procedure BindDetailDBEdit(AControl: TDBEdit; ASource: TDataSource;
  const AFieldName: string);
begin
  if AControl = nil then Exit;
  AControl.ReadOnly := True;
  AControl.Enabled := True;
  if (ASource <> nil) and (ASource.DataSet <> nil) and
    ASource.DataSet.Active and
    (ASource.DataSet.FindField(AFieldName) <> nil) then
  begin
    AControl.DataField := AFieldName;
    AControl.DataSource := ASource;
  end
  else
  begin
    AControl.DataSource := nil;
    AControl.Text := '';
  end;
end;

procedure BindDetailDBCombo(AControl: TDBComboBox; ASource: TDataSource;
  const AFieldName: string);
begin
  if AControl = nil then Exit;
  if AControl is TCodeComboBox then
    TCodeComboBox(AControl).EintraegeAktualisieren
  else
    AControl.Style := csDropDown;
  AControl.ReadOnly := True;
  AControl.Enabled := True;
  if (ASource <> nil) and (ASource.DataSet <> nil) and
    ASource.DataSet.Active and
    (ASource.DataSet.FindField(AFieldName) <> nil) then
  begin
    AControl.DataField := AFieldName;
    AControl.DataSource := ASource;
  end
  else
  begin
    AControl.DataSource := nil;
    AControl.Text := '';
  end;
end;

procedure TPersonDetailsDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TPersonDetailsDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

destructor TDetailsFrame.Destroy;
begin
  if FParentModule <> nil then FParentModule.RemoveFreeNotification(Self);
  FreeAndNil(FPersonLink);
  FreeAndNil(FDetailsLink);
  inherited Destroy;
end;

procedure TDetailsFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FParentModule) then
  begin
    FParentModule := nil;
    FGenealogyDataModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlyDetails(Self);
  end;
end;

procedure TDetailsFrame.SetGenealogyDataModule(
  const ADataModule: IGenealogyDataModule);
begin
  FGenealogyDataModule := ADataModule;
end;

procedure TDetailsFrame.BindePersonenDaten(ADataSet: TDataSet);
var
  I: Integer;
  ParentPanel: TWinControl;
begin
  if (FDetailsLink <> nil) and (FDetailsLink.DataSource <> nil) then
    raise EInvalidOperation.Create('Das Detailregister ist schreibgeschützt gebunden.');
  if FDetailsLink <> nil then
  begin
    FreeAndNil(FDetailsLink);
    if FParentModule <> nil then FParentModule.RemoveFreeNotification(Self);
    FParentModule := nil;
    if FParentStatus <> nil then
    begin
      ParentPanel := FParentStatus.Parent;
      FindComponent('SelectFatherButton').Free;
      FindComponent('SelectMotherButton').Free;
      FreeAndNil(FEditNameButton);
      FreeAndNil(FParentStatus);
      ParentPanel.Free;
    end;
    FreeAndNil(FReadOnlyDetails);
    if FReadOnlyControlState <> nil then
    begin
      FReadOnlyControlState.Restore;
      FreeAndNil(FReadOnlyControlState);
    end;
  end;
  if FPersonSource = nil then
  begin
    FPersonSource := TDataSource.Create(Self);
    FPersonLink := TPersonDetailsDataLink.Create;
    FPersonLink.OnChange := @UpdatePersonEditability;
    FPersonLink.DataSource := FPersonSource;
    for I := 0 to ComponentCount - 1 do
      if Components[I] is TDBEdit then
        TDBEdit(Components[I]).DataSource := FPersonSource
      else if Components[I] is TDBComboBox then
        TDBComboBox(Components[I]).DataSource := FPersonSource
      else if Components[I] is TDBCheckBox then
        TDBCheckBox(Components[I]).DataSource := FPersonSource
      else if Components[I] is TDBText then
        TDBText(Components[I]).DataSource := FPersonSource;
    ComboBox1.Enabled := False;
    ComboBox5.Enabled := False;
    ComboBox11.Enabled := False;
    ComboBox12.Enabled := False;
    ComboBox13.Enabled := False;
    ComboBox14.Enabled := False;
    ComboBox15.Enabled := False;
  end;
  FPersonSource.DataSet := ADataSet;
  for I := 0 to ComponentCount - 1 do
    if Components[I] is TDBEdit then
      TDBEdit(Components[I]).DataSource := FPersonSource
    else if Components[I] is TDBComboBox then
      TDBComboBox(Components[I]).DataSource := FPersonSource
    else if Components[I] is TDBCheckBox then
      TDBCheckBox(Components[I]).DataSource := FPersonSource
    else if Components[I] is TDBText then
      TDBText(Components[I]).DataSource := FPersonSource;
  if FVisualsReady then SetReadOnlyVisualsVisible(True);
  UpdatePersonEditability(Self);
end;

procedure TDetailsFrame.UpdatePersonEditability(Sender: TObject);
var
  I: Integer;
  Schreibgeschuetzt: Boolean;
begin
  Schreibgeschuetzt := (FPersonSource = nil) or
    (FPersonSource.DataSet = nil) or not FPersonSource.DataSet.Active or
    not FPersonSource.DataSet.CanModify;
  for I := 0 to ComponentCount - 1 do
    if Components[I] is TDBEdit then
      TDBEdit(Components[I]).ReadOnly := Schreibgeschuetzt
    else if Components[I] is TDBComboBox then
      TDBComboBox(Components[I]).ReadOnly := Schreibgeschuetzt
    else if Components[I] is TDBCheckBox then
      TDBCheckBox(Components[I]).ReadOnly := Schreibgeschuetzt;
end;

procedure TDetailsFrame.SetupReadOnlyVisuals;
var
  I: Integer;

  procedure AddControl(C: TControl);
  begin
    if C = nil then Exit;
    C.Enabled := True;
    SetLength(FVisualControls, Length(FVisualControls) + 1);
    FVisualControls[High(FVisualControls)] := C;
  end;

  procedure AddEdit(C: TDBEdit);
  begin
    if C = nil then Exit;
    AddControl(C);
    C.ReadOnly := True;
    C.TabStop := False;
  end;

  procedure AddCodeCombo(C: TCodeComboBox);
  begin
    if C = nil then Exit;
    AddControl(C);
    C.EintraegeAktualisieren;
    C.ReadOnly := True;
    C.TabStop := False;
  end;

  procedure AddCombo(C: TComboBox; ADropDown: Boolean);
  begin
    if C = nil then Exit;
    AddControl(C);
    if ADropDown then C.Style := csDropDown else C.Style := csSimple;
    C.ReadOnly := True;
    C.TabStop := False;
  end;

begin
  if FVisualsReady then Exit;
  FVisualsReady := True;
  for I := 0 to ControlCount - 1 do
  begin
    Controls[I].Visible := False;
    Controls[I].Enabled := False;
  end;
  FVisualControls := nil;

  AddControl(Label41);
  AddControl(Label63);
  AddControl(Label29);
  AddControl(Label30);
  AddControl(Label31);
  AddControl(Label32);
  AddControl(Label52);
  AddControl(Label33);
  AddControl(Label34);
  AddControl(Label39);
  AddControl(Label40);
  AddControl(Label42);
  AddControl(Label43);
  AddControl(Label60);
  AddControl(Label59);
  AddControl(Label58);
  AddControl(Label57);
  AddControl(Label50);
  AddControl(Shape4);
  Shape4.Height := 2;
  AddControl(Shape5);
  AddControl(Label68);
  AddControl(Label53);
  AddControl(Label99);
  AddControl(DBText2);

  AddEdit(DBEdit25);
  AddCodeCombo(dbeBegtag);
  AddEdit(DBEdit56);
  AddEdit(DBEdit55);
  AddEdit(DBEdit60);
  AddEdit(DBEdit52);
  AddEdit(DBEdit51);
  AddCodeCombo(dbeSttag);
  AddEdit(DBEdit59);
  AddCodeCombo(dbeTauftag);
  AddEdit(DBEdit48);
  AddEdit(DBEdit47);
  AddEdit(DBEdit44);
  AddEdit(DBEdit43);
  AddCodeCombo(dbeGebtag);
  AddEdit(DBEdit26);
  AddCodeCombo(dbeGeschlecht);
  AddEdit(DBEdit32);
  AddEdit(DBEdit33);
  AddEdit(DBEdit31);
  AddEdit(DBEdit19);

  AddCodeCombo(dbcReligion);
  AddControl(DBCheckBox2);
  DBCheckBox2.ReadOnly := True;
  DBCheckBox2.TabStop := False;

  AddCombo(ComboBox11, False);
  AddCombo(ComboBox12, False);
  AddCombo(ComboBox13, False);
  AddCombo(ComboBox14, False);
  AddCombo(ComboBox15, False);
  ComboBox11.Height := DBEdit32.Height;
  ComboBox12.Height := DBEdit32.Height;
  ComboBox13.Height := DBEdit32.Height;
  ComboBox14.Height := DBEdit32.Height;
  ComboBox15.Height := DBEdit32.Height;
  AddControl(ComboBox16);
  ComboBox16.Style := csDropDown;
  ComboBox16.ReadOnly := True;
  ComboBox16.TabStop := False;
  AddControl(ComboBox17);
  ComboBox17.Style := csDropDown;
  ComboBox17.ReadOnly := True;
  ComboBox17.TabStop := False;
  AddControl(ComboBox18);
  ComboBox18.Style := csDropDown;
  ComboBox18.ReadOnly := True;
  ComboBox18.TabStop := False;
  AddControl(ComboBox19);
  ComboBox19.Style := csDropDown;
  ComboBox19.ReadOnly := True;
  ComboBox19.TabStop := False;
  ComboBox16.Height := DBEdit32.Height;
  ComboBox17.Height := DBEdit32.Height;
  ComboBox18.Height := DBEdit32.Height;
  ComboBox19.Height := DBEdit32.Height;

  FNameEdit := TTextHintEdit.Create(Self);
  FNameEdit.Name := 'ReadOnlyNameEdit';
  FNameEdit.Parent := Self;
  FNameEdit.Font.Assign(DBEdit33.Font);
  FNameEdit.TextHint := 'Name eingeben';
  FNameEdit.ReadOnly := True;
  FNameEdit.TabStop := False;
  FNameEdit.SetBounds(ComboBox10.Left, ComboBox10.Top, ComboBox10.Width,
    DBEdit33.Height);
  AddControl(FNameEdit);

  FTitleLabel := TLabel.Create(Self);
  FTitleLabel.Name := 'ReadOnlyTitleLabel';
  FTitleLabel.Parent := Self;
  FTitleLabel.Font.Assign(Label31.Font);
  FTitleLabel.Caption := 'Titel';
  FTitleLabel.AutoSize := False;
  FTitleLabel.Transparent := True;
  FTitleLabel.SetBounds(DBEdit32.Left + DBEdit32.Width + 8,
    DBEdit32.Top + 4, 60, Label31.Height);
  AddControl(FTitleLabel);

  FTitleEdit := TTextHintEdit.Create(Self);
  FTitleEdit.Name := 'ReadOnlyTitleEdit';
  FTitleEdit.Parent := Self;
  FTitleEdit.Font.Assign(DBEdit32.Font);
  FTitleEdit.Hint := 'Mehrere Titel mit Semikolon trennen; Semikolon im Titel als \; eingeben';
  FTitleEdit.ShowHint := True;
  FTitleEdit.TextHint := 'Titel eingeben';
  FTitleEdit.ReadOnly := True;
  FTitleEdit.TabStop := False;
  FTitleEdit.SetBounds(FTitleLabel.Left + FTitleLabel.Width + 8,
    DBEdit32.Top, DBEdit19.Left + DBEdit19.Width -
    (FTitleLabel.Left + FTitleLabel.Width + 8), DBEdit32.Height);
  AddControl(FTitleEdit);
end;

procedure TDetailsFrame.SetReadOnlyVisualsVisible(AVisible: Boolean);
var
  I: Integer;
begin
  for I := 0 to High(FVisualControls) do
    if FVisualControls[I] <> nil then
      FVisualControls[I].Visible := AVisible;
end;

procedure TDetailsFrame.ConfigureReadOnlyDetailFields(
  ASource: TDataSource);
begin
  if not FVisualsReady then Exit;
  if (ASource <> nil) and DetailHasField(ASource.DataSet, 'Nummer') then
  begin
    DBText2.DataField := 'Nummer';
    DBText2.DataSource := ASource;
  end
  else
  begin
    DBText2.DataSource := nil;
    DBText2.Caption := '';
  end;

  BindDetailDBEdit(DBEdit25, ASource, 'IDNR');
  BindDetailDBCombo(dbeBegtag, ASource, 'Begtag');
  BindDetailDBEdit(DBEdit56, ASource, 'Begmonat');
  BindDetailDBEdit(DBEdit55, ASource, 'Begjahr');
  BindDetailDBEdit(DBEdit60, ASource, 'Todesurs');
  BindDetailDBEdit(DBEdit52, ASource, 'Stjahr');
  BindDetailDBEdit(DBEdit51, ASource, 'Stmonat');
  BindDetailDBCombo(dbeSttag, ASource, 'Sttag');
  BindDetailDBEdit(DBEdit59, ASource, 'Taufpat');
  BindDetailDBCombo(dbeTauftag, ASource, 'Tauftag');
  BindDetailDBEdit(DBEdit48, ASource, 'Taufmonat');
  BindDetailDBEdit(DBEdit47, ASource, 'Taufjahr');
  BindDetailDBEdit(DBEdit44, ASource, 'Gebjahr');
  BindDetailDBEdit(DBEdit43, ASource, 'Gebmonat');
  BindDetailDBCombo(dbeGebtag, ASource, 'Gebtag');
  BindDetailDBEdit(DBEdit26, ASource, 'Lebensort');
  BindDetailDBCombo(dbeGeschlecht, ASource, 'Geschlecht');
  BindDetailDBEdit(DBEdit32, ASource, 'Beruf');
  BindDetailDBEdit(DBEdit33, ASource, 'Vornamen');
  BindDetailDBEdit(DBEdit31, ASource, 'Namex');
  BindDetailDBEdit(DBEdit19, ASource, 'Rufname');

  BindDetailDBCombo(dbcReligion, ASource, 'Religion');
  BindDetailDBCombo(ComboBox16, ASource, 'Gebort');
  BindDetailDBCombo(ComboBox17, ASource, 'Taufort');
  BindDetailDBCombo(ComboBox18, ASource, 'Stort');
  BindDetailDBCombo(ComboBox19, ASource, 'Begort');
  ComboBox16.Height := DBEdit32.Height;
  ComboBox17.Height := DBEdit32.Height;
  ComboBox18.Height := DBEdit32.Height;
  ComboBox19.Height := DBEdit32.Height;

  if (ASource <> nil) and DetailHasField(ASource.DataSet, 'Lebt') then
  begin
    DBCheckBox2.DataField := 'Lebt';
    DBCheckBox2.DataSource := ASource;
  end
  else
  begin
    DBCheckBox2.DataSource := nil;
    DBCheckBox2.Checked := False;
  end;
end;

procedure TDetailsFrame.UpdateReadOnlyDetailVisuals;
var
  Data: TDataSet;
  Value: string;
begin
  if not FVisualsReady then Exit;
  Data := nil;
  if (FDetailsLink <> nil) and FDetailsLink.Active then
    Data := FDetailsLink.DataSet;
  if FNameEdit <> nil then
    FNameEdit.Text := DetailFieldText(Data, 'Name');
  if FTitleEdit <> nil then
    FTitleEdit.Text := DetailFieldText(Data, 'Kommentar');
  if ComboBox11 <> nil then ComboBox11.Text := DetailFieldText(Data, 'Quelle');
  if ComboBox12 <> nil then ComboBox12.Text := DetailFieldText(Data, 'Quellg');
  if ComboBox13 <> nil then ComboBox13.Text := DetailFieldText(Data, 'Quellt');
  if ComboBox14 <> nil then ComboBox14.Text := DetailFieldText(Data, 'Quelles');
  if ComboBox15 <> nil then ComboBox15.Text := DetailFieldText(Data, 'Quelleb');
  if (DBCheckBox2 <> nil) and (DBCheckBox2.DataSource = nil) then
  begin
    Value := Trim(DetailFieldText(Data, 'Lebt'));
    DBCheckBox2.Checked := SameText(Value, 'j') or (Value = '1') or
      SameText(Value, 'true');
  end;
end;

procedure TDetailsFrame.BindReadOnlySelection(ASource: TDataSource);
begin
  if (ASource <> nil) and
     ((ASource.DataSet = nil) or not ASource.DataSet.Active or
      ASource.AutoEdit or ASource.DataSet.CanModify) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if (ASource = nil) and (FParentModule <> nil) then
  begin
    FParentModule.RemoveFreeNotification(Self);
    FParentModule := nil;
  end;
  if ASource = nil then
    FGenealogyDataModule := nil;
  if FPersonSource <> nil then
  begin
    FPersonSource.DataSet := nil;
    UpdatePersonEditability(Self);
  end;
  if FReadOnlyDetails = nil then
  begin
    SetupReadOnlyVisuals;
    FReadOnlyDetails := TMemo.Create(Self);
    FReadOnlyDetails.Name := 'ReadOnlyPersonDetails';
    FReadOnlyDetails.Parent := Self;
    FReadOnlyDetails.Font.Assign(Screen.MenuFont);
    FReadOnlyDetails.Align := alClient;
    FReadOnlyDetails.BorderSpacing.Around := 12;
    FReadOnlyDetails.ReadOnly := True;
    FReadOnlyDetails.ScrollBars := ssAutoVertical;
    FReadOnlyDetails.Visible := False;
    FDetailsLink := TPersonDetailsDataLink.Create;
    FDetailsLink.ReadOnly := True;
    FDetailsLink.OnChange := @UpdateReadOnlyDetails;
  end;
  FDetailsLink.DataSource := ASource;
  SetReadOnlyVisualsVisible(ASource <> nil);
  ConfigureReadOnlyDetailFields(ASource);
  UpdateReadOnlyDetails(Self);
end;

procedure TDetailsFrame.BindParentNavigation(AModule: TGenealogyDataModule);
var
  Panel: TPanel;
  FatherButton, MotherButton: TButton;
  RowHeight: Integer;
begin
  if (AModule = nil) or (FDetailsLink = nil) or (FDetailsLink.DataSource = nil) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FParentModule <> nil then FParentModule.RemoveFreeNotification(Self);
  FParentModule := AModule;
  FParentModule.FreeNotification(Self);
  if FParentStatus <> nil then
  begin
    UpdateReadOnlyDetails(Self);
    Exit;
  end;
  Panel := TPanel.Create(Self);
  Panel.Name := 'ReadOnlyParentNavigation';
  Panel.Caption := '';
  Panel.Parent := Self;
  Panel.BevelOuter := bvNone;
  Panel.Align := alTop;
  FatherButton := TButton.Create(Self);
  FatherButton.Name := 'SelectFatherButton';
  FatherButton.Parent := Panel;
  FatherButton.Font.Assign(Screen.MenuFont);
  FatherButton.AutoSize := True;
  FatherButton.Caption := 'Zum Vater';
  FatherButton.SetBounds(12, 8, FatherButton.Width, FatherButton.Height);
  FatherButton.OnClick := @SelectFather;
  MotherButton := TButton.Create(Self);
  MotherButton.Name := 'SelectMotherButton';
  MotherButton.Parent := Panel;
  MotherButton.Font.Assign(Screen.MenuFont);
  MotherButton.AutoSize := True;
  MotherButton.Caption := 'Zur Mutter';
  MotherButton.Left := FatherButton.Left + FatherButton.Width + 8;
  MotherButton.Top := FatherButton.Top;
  MotherButton.AnchorToNeighbour(akLeft, 8, FatherButton);
  MotherButton.OnClick := @SelectMother;
  FEditNameButton := TButton.Create(Self);
  FEditNameButton.Name := 'EditPersonNameButton';
  FEditNameButton.Parent := Panel;
  FEditNameButton.Font.Assign(Screen.MenuFont);
  FEditNameButton.AutoSize := True;
  FEditNameButton.Caption := 'Namen ändern';
  FEditNameButton.Left := MotherButton.Left + MotherButton.Width + 8;
  FEditNameButton.Top := MotherButton.Top;
  FEditNameButton.AnchorToNeighbour(akLeft, 8, MotherButton);
  FEditNameButton.OnClick := FOnEditName;
  FEditNameButton.Visible := Assigned(FOnEditName);
  RowHeight := FatherButton.Height;
  if MotherButton.Height > RowHeight then RowHeight := MotherButton.Height;
  FParentStatus := TLabel.Create(Self);
  FParentStatus.Name := 'ParentNavigationStatus';
  FParentStatus.Parent := Panel;
  FParentStatus.Font.Assign(Screen.MenuFont);
  FParentStatus.Caption := '';
  FParentStatus.AutoSize := False;
  FParentStatus.SetBounds(12, FatherButton.Top + RowHeight + 4,
    Panel.ClientWidth - 24, RowHeight);
  FParentStatus.Anchors := [akLeft, akTop, akRight];
  Panel.Height := FParentStatus.Top + FParentStatus.Height + 4;
  Panel.Visible := False;
  if FReadOnlyDetails <> nil then
  begin
    FReadOnlyDetails.Align := alNone;
    FReadOnlyDetails.SetBounds(0, Panel.Height + 4, ClientWidth,
      ClientHeight - Panel.Height - 4);
  end;
  Realign;
  UpdateReadOnlyDetails(Self);
end;

procedure TDetailsFrame.SetEditNameAction(AAction: TNotifyEvent);
begin
  FOnEditName := AAction;
  if FEditNameButton <> nil then
  begin
    FEditNameButton.OnClick := AAction;
    FEditNameButton.Visible := Assigned(AAction);
    UpdateReadOnlyDetails(Self);
  end;
end;

procedure TDetailsFrame.SelectParent(AParent: TConfiguredParentKind);
var
  ResultCode: TConfiguredParentResult;
begin
  if (FParentModule = nil) or (FDetailsLink = nil) then
  begin
    FParentStatus.Caption := 'Personenauswahl ist nicht verfügbar.';
    Exit;
  end;
  try
    ResultCode := FParentModule.SelectConfiguredParent(FDetailsLink.DataSource, AParent);
    case ResultCode of
      cprFound: FParentStatus.Caption := 'Elternteil ausgewählt.';
      cprNoPerson: FParentStatus.Caption := 'Keine Person ausgewählt.';
      cprFieldMissing: FParentStatus.Caption := 'Elternfeld ist nicht verfügbar.';
      cprNotEntered: FParentStatus.Caption := 'Kein Elternteil eingetragen.';
      cprInvalid: FParentStatus.Caption := 'Elternverweis ist ungültig.';
      cprNotFound: FParentStatus.Caption := 'Elternteil nicht gefunden.';
      cprAmbiguous: FParentStatus.Caption := 'Elternnummer ist mehrfach vorhanden.';
      cprUnavailable: FParentStatus.Caption := 'Personenauswahl ist nicht verfügbar.';
    end;
  except
    FParentStatus.Caption := 'Elternnavigation fehlgeschlagen.';
  end;
end;

procedure TDetailsFrame.SelectFather(Sender: TObject);
begin
  SelectParent(cpFather);
end;

procedure TDetailsFrame.SelectMother(Sender: TObject);
begin
  SelectParent(cpMother);
end;

procedure TDetailsFrame.UpdateReadOnlyDetails(Sender: TObject);
const
  Names: array[0..15] of string =
    ('Nummer', 'Name', 'Vornamen', 'Beruf', 'Lebensort',
     'Gebtag', 'Gebmonat', 'Gebjahr', 'Gebort',
     'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort',
     'Sttag', 'Stmonat', 'Stjahr');
  Captions: array[0..15] of string =
    ('Nummer', 'Name', 'Vornamen', 'Beruf', 'Wohnort',
     'Geburtstag', 'Geburtsmonat', 'Geburtsjahr', 'Geburtsort',
     'Tauftag', 'Taufmonat', 'Taufjahr', 'Taufort',
     'Sterbetag', 'Sterbemonat', 'Sterbejahr');
var
  Data: TDataSet;
  Field: TField;
  Value, FatherText, MotherText: string;
  Father, Mother: TConfiguredParentInfo;
  I, J: Integer;

  function ParentText(const ParentInfo: TConfiguredParentInfo): string;
  var
    Surname, GivenNames: string;
  begin
    case ParentInfo.Status of
      cprFound:
        begin
          Surname := ParentInfo.Surname;
          GivenNames := ParentInfo.GivenNames;
          if Surname = '' then Surname := '(Name nicht eingetragen)';
          if GivenNames = '' then GivenNames := '(Vornamen nicht eingetragen)';
          Result := IntToStr(ParentInfo.Number) + ' ' + Surname + ' ' + GivenNames;
        end;
      cprNoPerson: Result := '(keine Person ausgewählt)';
      cprFieldMissing: Result := '(Feld nicht verfügbar)';
      cprNotEntered: Result := '(nicht eingetragen)';
      cprInvalid: Result := '(ungültiger Verweis)';
      cprNotFound: Result := IntToStr(ParentInfo.Number) + ' (Person nicht gefunden)';
      cprAmbiguous: Result := IntToStr(ParentInfo.Number) + ' (Nummer mehrfach vorhanden)';
      else Result := '(Personenauswahl nicht verfügbar)';
    end;
  end;

begin
  if FReadOnlyDetails = nil then Exit;
  if FEditNameButton <> nil then
    FEditNameButton.Enabled := Assigned(FOnEditName) and
      (FParentModule <> nil) and FParentModule.CanWriteConfiguredPerson and
      (FDetailsLink <> nil) and FDetailsLink.Active and
      (FDetailsLink.DataSet <> nil) and not FDetailsLink.DataSet.IsEmpty;
  if FParentStatus <> nil then FParentStatus.Caption := '';
  FReadOnlyDetails.Lines.BeginUpdate;
  try
    FReadOnlyDetails.Clear;
    if (FDetailsLink = nil) or not FDetailsLink.Active or
       (FDetailsLink.DataSet = nil) then
    begin
      FReadOnlyDetails.Lines.Add('Keine Person ausgewählt.');
      Exit;
    end;
    Data := FDetailsLink.DataSet;
    try
      if Data.IsEmpty then
      begin
        FReadOnlyDetails.Lines.Add('Keine Person ausgewählt.');
        Exit;
      end;
      FReadOnlyDetails.Lines.Add('Personendetails (nur Lesen)');
      if FParentStatus <> nil then
      begin
        FatherText := '(Personenauswahl nicht verfügbar)';
        MotherText := FatherText;
        if FParentModule <> nil then
          try
            FParentModule.GetConfiguredParentDetails(FDetailsLink.DataSource,
              Father, Mother);
            FatherText := ParentText(Father);
            MotherText := ParentText(Mother);
          except
            FatherText := '(Anzeige fehlgeschlagen)';
            MotherText := FatherText;
          end;
      end;
      for I := Low(Names) to High(Names) do
      begin
        Field := Data.FindField(Names[I]);
        if Field = nil then Value := '(Feld nicht verfügbar)'
        else if Field.IsNull then Value := '(nicht eingetragen)'
        else
        begin
          Value := TrimRight(Field.AsString);
          if Value = '' then Value := '(nicht eingetragen)'
          else if (Field is TStringField) and
                  (TStringField(Field).CodePage <> CP_UTF8) then
            for J := 1 to Length(Value) do
              if Ord(Value[J]) > 127 then
              begin
                Value := '(Zeichenkodierung nicht unterstützt)';
                Break;
              end;
        end;
        FReadOnlyDetails.Lines.Add(Captions[I] + ': ' + Value);
        if (I = 2) and (FParentStatus <> nil) then
        begin
          FReadOnlyDetails.Lines.Add('Vater: ' + FatherText);
          FReadOnlyDetails.Lines.Add('Mutter: ' + MotherText);
        end;
      end;
    except
      FReadOnlyDetails.Clear;
      FReadOnlyDetails.Lines.Add('Personendetails konnten nicht gelesen werden.');
    end;
  finally
    FReadOnlyDetails.Lines.EndUpdate;
    UpdateReadOnlyDetailVisuals;
  end;
end;

procedure TDetailsFrame.TabSheet3Enter(Sender: TObject);
begin
end;

procedure TDetailsFrame.TabSheet3Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.DBEdit55Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.DBEdit52Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.DBEdit47Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.DBEdit44Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.DBEdit40Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.DBComboBox7Exit(Sender: TObject);
begin
  if (FDetailsLink <> nil) or (FPersonSource <> nil) or
     (Trim(dbcReligion.Text) = '') then Exit;
  if FGenealogyDataModule = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'The genealogy data module interface has not been initialized.');
  FGenealogyDataModule.PersonenReligion.AsString := dbcReligion.Text;
end;

procedure TDetailsFrame.ComboBox5Change(Sender: TObject);
var
  parentForm: TCustomForm;
begin
  parentForm := GetParentForm(Self);
  if parentForm = nil then
    raise EInvalidOperation.Create(
      'The details frame must belong to a form before changing focus.');
  parentForm.ActiveControl := Edit4;
end;

procedure TDetailsFrame.ComboBox5Exit(Sender: TObject);
begin
  if Pos('heschl', ComboBox5.Text) > 0 then
    ComboBox5.Text := 'Eheschliessung';

  if Pos('dere Bez', ComboBox5.Text) > 0 then
    ComboBox5.Text := 'andere Beziehung';
end;

procedure TDetailsFrame.DBEdit32Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.DBEdit33Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox1Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox1KeyPress(Sender: TObject;
  var Key: Char);
begin
end;

procedure TDetailsFrame.ComboBox10Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox11Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox12Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox13Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox14Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox15Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox16Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox17Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox18Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox19Exit(Sender: TObject);
begin
end;

procedure TDetailsFrame.DBEdit19Exit(Sender: TObject);
begin
end;

end.
