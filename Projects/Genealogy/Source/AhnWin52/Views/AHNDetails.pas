unit AHNDetails;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, DB,
  GenealogyDataModuleAccess, AHNDatenmodul, AHW52FrameControlState,
  AHNTextHint, AHNCodeCombo, AHNVirtuelleEditoren, AHNPersonenReferenzEdit;

type
  TDetailTabStop = record
    Control: TWinControl;
    TabStop: Boolean;
  end;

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
    lblKindvon: TLabel;
    lblNr: TLabel;
    lblID: TLabel;
    lblName: TLabel;
    lblVornamen: TLabel;
    lblBeruf: TLabel;
    lblGeschlecht: TLabel;
    lblLebtein: TLabel;
    lblGeb: TLabel;
    lblGet: TLabel;
    lblTaufp: TLabel;
    lblGest: TLabel;
    lblTU: TLabel;
    lblBest: TLabel;
    lblWochentagBeerdigung: TLabel;
    lblWochentagTod: TLabel;
    lblWochentagTaufe: TLabel;
    lblWochentagGeburt: TLabel;
    lblAndereNamensschreibweisen: TLabel;
    lblFamilienname: TLabel;
    shpAKAWarnung: TShape;
    shpFamiliennameWarnung: TShape;
    lblHeirat: TLabel;
    lblKirchlich: TLabel;
    lblTrauzeugen: TLabel;
    lblStandesamt: TLabel;
    lblTrauzeugen2: TLabel;
    lblScheidTrenn: TLabel;
    shpWert4: TShape;
    shpWert5: TShape;
    dbtNummer: TDBText;
    lblBekenntnis: TLabel;
    lblQuellen: TLabel;
    lblRufname: TLabel;
    edtWert32: TEdit;
    dbeIDNR: TTextHintDBEdit;
    dbeBegtag: TDatumTagComboBox;
    dbeBegmonat: TTextHintDBEdit;
    dbeBegjahr: TTextHintDBEdit;
    dbeTodesurs: TTextHintDBEdit;
    dbeStjahr: TTextHintDBEdit;
    dbeStmonat: TTextHintDBEdit;
    dbeSttag: TDatumTagComboBox;
    dbeTaufpat: TPersonenReferenzEdit;
    dbeTauftag: TDatumTagComboBox;
    dbeTaufmonat: TTextHintDBEdit;
    dbeTaufjahr: TTextHintDBEdit;
    dbeGebjahr: TTextHintDBEdit;
    dbeGebmonat: TTextHintDBEdit;
    dbeGebtag: TDatumTagComboBox;
    dbeLebensort: TTextHintDBComboBox;
    dbeGeschlecht: TGeschlechtComboBox;
    dbcReligion: TReligionComboBox;
    dbcLebt: TDBCheckBox;
    dbeNamex: TPersonenAKAEdit;
    dbeFamilienname: TPersonenFamiliennameEdit;
    edtWert4: TEdit;
    edtWert30: TEdit;
    edtWert15: TEdit;
    panWert1: TPanel;
    lblArtderVerbindung: TLabel;
    cmbWert5: TComboBox;
    dbeBeruf: TTextHintDBEdit;
    dbeVornamen: TTextHintDBEdit;
    cmbWert1: TComboBox;
    cmbWert10: TDBComboBox;
    cmbWert11: TComboBox;
    cmbWert12: TComboBox;
    cmbWert13: TComboBox;
    cmbWert14: TComboBox;
    cmbWert15: TComboBox;
    cmbWert16: TDBComboBox;
    cmbWert17: TDBComboBox;
    cmbWert18: TDBComboBox;
    cmbWert19: TDBComboBox;
    dbeRufname: TTextHintDBEdit;
    procedure TabSheet3Enter(Sender: TObject);
    procedure TabSheet3Exit(Sender: TObject);
    procedure PersonenDatumJahrVerlassen(Sender: TObject);
    procedure GeschlechtVerlassen(Sender: TObject);
    procedure DBComboBox7Exit(Sender: TObject);
    procedure VerbindungsartGeaendert(Sender: TObject);
    procedure VerbindungsartVerlassen(Sender: TObject);
    procedure BerufVerlassen(Sender: TObject);
    procedure VornamenVerlassen(Sender: TObject);
    procedure EheEntwurfsortVerlassen(Sender: TObject);
    procedure ComboBox1KeyPress(Sender: TObject; var Key: Char);
    procedure NameOderOrtVerlassen(Sender: TObject);
    procedure QuellenfeldVerlassen(Sender: TObject);
  private
    FReadOnlyDetails: TMemo;
    FReadOnlyControlState: TFrameControlState;
    FDetailsLink: TPersonDetailsDataLink;
    FPersonSource: TDataSource;
    FPersonLink: TPersonDetailsDataLink;
    FEntwurf: IPersonenEntwurf;
    FEntwurfVorherigeQuelle: TDataSource;
    FParentModule: TDataModule2;
    FGenealogyDataModule: IGenealogyDataModule;
    FParentStatus: TLabel;
    FEditNameButton: TButton;
    FOnEditName: TNotifyEvent;
    FNameEdit, FTitleEdit: TEdit;
    FCommentEdit: TPersonenTitelEdit;
    FTitleLabel: TLabel;
    FEntwurfBestaetigenButton, FEntwurfAbbrechenButton: TButton;
    FOnPersonenEntwurfBeendet: TNotifyEvent;
    FVisualControls: array of TControl;
    FRememberedTabStops: array of TDetailTabStop;
    FVisualsReady: Boolean;
    procedure EntwurfBestaetigenClick(Sender: TObject);
    procedure EntwurfAbbrechenClick(Sender: TObject);
    procedure EnsureEntwurfButtons;
    procedure SetupReadOnlyVisuals;
    procedure SetReadOnlyVisualsVisible(AVisible: Boolean);
    procedure ConfigureReadOnlyDetailFields(ASource: TDataSource);
    procedure UpdateReadOnlyDetailVisuals;
    procedure UpdatePersonEditability(Sender: TObject);
    procedure RememberTabStop(AControl: TWinControl);
    procedure RestoreTabStop(AControl: TWinControl; AEditable: Boolean);
    procedure LadePersonenlisten;
    procedure SetzeQuellenfelderLesend;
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
    procedure BindePersonenEntwurf(const AEntwurf: IPersonenEntwurf);
    procedure BeendePersonenEntwurf(AUebernehmen: Boolean);
    function PersonenEntwurfAktiv: Boolean;
    procedure FocusPrimaryField;
    procedure BindReadOnlySelection(ASource: TDataSource);
    procedure BindParentNavigation(AModule: TDataModule2);
    procedure SetEditNameAction(AAction: TNotifyEvent);
    property OnPersonenEntwurfBeendet: TNotifyEvent
      read FOnPersonenEntwurfBeendet write FOnPersonenEntwurfBeendet;
  end;

implementation

{$R *.lfm}
{$WARN 5024 OFF}

uses Dialogs, DateWeekdayAbbreviation, AHNPersonenBezeichnung;

procedure UpdateDetailWeekday(ALabel: TLabel; const ADay, AMonth, AYear: string);
begin
  ALabel.Caption := ResolveDateWeekdayAbbreviation(
    ADay + '.' + AMonth + '.' + AYear);
end;

procedure ValidateDetailDate(const ADay, AMonth, AYear: string);
var
  MessageText: string;
begin
  MessageText := DateValidationMessage(ADay, AMonth, AYear);
  if MessageText <> '' then ShowMessage(MessageText);
end;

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
  FOnPersonenEntwurfBeendet := nil;
  if FEntwurf <> nil then
  begin
    FEntwurf.Verwerfen;
    FEntwurf := nil;
  end;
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
    if not (csDestroying in ComponentState) then
    begin
      LadePersonenlisten;
      UpdateReadOnlyDetails(Self);
    end;
  end;
end;

procedure TDetailsFrame.RememberTabStop(AControl: TWinControl);
var
  I: Integer;
begin
  if AControl = nil then Exit;
  for I := 0 to High(FRememberedTabStops) do
    if FRememberedTabStops[I].Control = AControl then Exit;
  SetLength(FRememberedTabStops, Length(FRememberedTabStops) + 1);
  FRememberedTabStops[High(FRememberedTabStops)].Control := AControl;
  FRememberedTabStops[High(FRememberedTabStops)].TabStop := AControl.TabStop;
end;

procedure TDetailsFrame.RestoreTabStop(AControl: TWinControl;
  AEditable: Boolean);
var
  I: Integer;
begin
  if AControl = nil then Exit;
  for I := 0 to High(FRememberedTabStops) do
    if FRememberedTabStops[I].Control = AControl then
    begin
      AControl.TabStop := AEditable and FRememberedTabStops[I].TabStop;
      Exit;
    end;
end;

procedure TDetailsFrame.LadePersonenlisten;
var
  Values: TStringList;

  procedure ApplyCombo(Combo: TComboBox);
  var
    OldText: string;
  begin
    if Combo = nil then Exit;
    OldText := Combo.Text;
    Combo.Items.Assign(Values);
    Combo.Text := OldText;
  end;

  procedure ApplyDBCombo(Combo: TDBComboBox);
  var
    OldText: string;
  begin
    if Combo = nil then Exit;
    OldText := Combo.Text;
    Combo.Items.Assign(Values);
    Combo.Text := OldText;
  end;

begin
  if (cmbWert10 = nil) or (dbeLebensort = nil) or
     (cmbWert16 = nil) or (cmbWert17 = nil) or
     (cmbWert18 = nil) or (cmbWert19 = nil) then Exit;
  Values := TStringList.Create;
  try
    Values.Clear;
    if FGenealogyDataModule <> nil then
      try
        FGenealogyDataModule.ReadConfiguredSurnames(Values);
      except
        on E: Exception do Values.Clear;
      end;
    ApplyDBCombo(cmbWert10);
    Values.Clear;
    if FGenealogyDataModule <> nil then
      try
        FGenealogyDataModule.ReadConfiguredPlaces(Values);
      except
        on E: Exception do Values.Clear;
      end;
    ApplyDBCombo(cmbWert16);
    ApplyDBCombo(cmbWert17);
    ApplyDBCombo(cmbWert18);
    ApplyDBCombo(cmbWert19);
    ApplyDBCombo(dbeLebensort);
  finally
    Values.Free;
  end;
end;

procedure TDetailsFrame.SetzeQuellenfelderLesend;
var
  Combo: TComboBox;
  I: Integer;
begin
  for I := 11 to 15 do
  begin
    Combo := FindComponent('cmbWert' + IntToStr(I)) as TComboBox;
    if Combo = nil then Continue;
    Combo.ReadOnly := True;
    Combo.Enabled := False;
    Combo.TabStop := False;
  end;
end;

procedure TDetailsFrame.SetGenealogyDataModule(
  const ADataModule: IGenealogyDataModule);
begin
  FGenealogyDataModule := ADataModule;
  LadePersonenlisten;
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
    begin
      if Components[I] = FCommentEdit then Continue;
      if Components[I] is TDBEdit then
      begin
        if (Components[I] <> dbeNamex) and
           (Components[I] <> dbeFamilienname) then
          TDBEdit(Components[I]).DataSource := FPersonSource;
      end
      else if Components[I] is TDBComboBox then
        TDBComboBox(Components[I]).DataSource := FPersonSource
      else if Components[I] is TDBCheckBox then
        TDBCheckBox(Components[I]).DataSource := FPersonSource
      else if Components[I] is TDBText then
        TDBText(Components[I]).DataSource := FPersonSource;
    end;
    cmbWert1.Enabled := False;
    cmbWert5.Enabled := False;
    cmbWert11.Enabled := False;
    cmbWert12.Enabled := False;
    cmbWert13.Enabled := False;
    cmbWert14.Enabled := False;
    cmbWert15.Enabled := False;
  end;
  dbeNamex.DataSource := nil;
  dbeFamilienname.DataSource := nil;
  FPersonSource.DataSet := ADataSet;
  for I := 0 to ComponentCount - 1 do
  begin
    if Components[I] = FCommentEdit then Continue;
    if Components[I] is TDBEdit then
    begin
      if ((Components[I] = dbeNamex) or
          (Components[I] = dbeFamilienname)) and
         ((FPersonSource.DataSet = nil) or
          (FPersonSource.DataSet.Active and
           (FPersonSource.DataSet.FindField(
             TDBEdit(Components[I]).DataField) = nil)) or
          (not FPersonSource.DataSet.Active and
           (FPersonSource.DataSet.FieldDefs.Count > 0) and
           (FPersonSource.DataSet.FieldDefs.IndexOf(
             TDBEdit(Components[I]).DataField) < 0))) then
        TDBEdit(Components[I]).DataSource := nil
      else
        TDBEdit(Components[I]).DataSource := FPersonSource;
    end
    else if Components[I] is TDBComboBox then
      TDBComboBox(Components[I]).DataSource := FPersonSource
    else if Components[I] is TDBCheckBox then
      TDBCheckBox(Components[I]).DataSource := FPersonSource
    else if Components[I] is TDBText then
      TDBText(Components[I]).DataSource := FPersonSource;
  end;
  if FCommentEdit <> nil then
  begin
    FCommentEdit.DataSource := nil;
    FCommentEdit.Visible := False;
  end;
  if cmbWert10 <> nil then cmbWert10.Visible := True;
  if FVisualsReady then SetReadOnlyVisualsVisible(True);
  UpdatePersonEditability(Self);
  UpdateReadOnlyDetailVisuals;
end;

procedure TDetailsFrame.BindePersonenEntwurf(
  const AEntwurf: IPersonenEntwurf);
var
  I: Integer;
begin
  if (AEntwurf = nil) or not AEntwurf.Aktiv or
     (AEntwurf.DataSource = nil) or (AEntwurf.DataSource.DataSet = nil) or
     not AEntwurf.DataSource.DataSet.Active then
    raise EInvalidOperation.Create(
      'Der Personenentwurf ist nicht aktiv oder hat kein DataSet.');
  if (FEntwurf <> nil) and FEntwurf.Aktiv then
    raise EInvalidOperation.Create('Es ist bereits ein Personenentwurf gebunden.');
  if not FVisualsReady then SetupReadOnlyVisuals;
  FEntwurf := AEntwurf;
  if (FDetailsLink <> nil) and (FDetailsLink.DataSource <> nil) then
  begin
    FEntwurfVorherigeQuelle := FDetailsLink.DataSource;
    FDetailsLink.DataSource := nil;
  end
  else
    FEntwurfVorherigeQuelle := nil;

  if FPersonSource = nil then
  begin
    FPersonSource := TDataSource.Create(Self);
    FPersonLink := TPersonDetailsDataLink.Create;
    FPersonLink.OnChange := @UpdatePersonEditability;
    FPersonLink.DataSource := FPersonSource;
  end;
  FPersonSource.DataSet := AEntwurf.DataSource.DataSet;
  for I := 0 to ComponentCount - 1 do
  begin
    if Components[I] is TDBEdit then
    begin
      if (TDBEdit(Components[I]).DataField <> '') and
         (FPersonSource.DataSet.FindField(
           TDBEdit(Components[I]).DataField) <> nil) then
        TDBEdit(Components[I]).DataSource := FPersonSource
      else
        TDBEdit(Components[I]).DataSource := nil;
    end
    else if Components[I] is TDBComboBox then
    begin
      if (TDBComboBox(Components[I]).DataField <> '') and
         (FPersonSource.DataSet.FindField(
           TDBComboBox(Components[I]).DataField) <> nil) then
        TDBComboBox(Components[I]).DataSource := FPersonSource
      else
        TDBComboBox(Components[I]).DataSource := nil;
    end
    else if Components[I] is TDBCheckBox then
    begin
      if (TDBCheckBox(Components[I]).DataField <> '') and
         (FPersonSource.DataSet.FindField(
           TDBCheckBox(Components[I]).DataField) <> nil) then
        TDBCheckBox(Components[I]).DataSource := FPersonSource
      else
        TDBCheckBox(Components[I]).DataSource := nil;
    end
    else if Components[I] is TDBText then
    begin
      if (TDBText(Components[I]).DataField <> '') and
         (FPersonSource.DataSet.FindField(
           TDBText(Components[I]).DataField) <> nil) then
        TDBText(Components[I]).DataSource := FPersonSource
      else
        TDBText(Components[I]).DataSource := nil;
    end;
  end;
  if FVisualsReady then SetReadOnlyVisualsVisible(True);
  if FNameEdit <> nil then FNameEdit.Visible := False;
  if FTitleEdit <> nil then FTitleEdit.Visible := False;
  if cmbWert10 <> nil then
  begin
    cmbWert10.Visible := True;
    cmbWert10.Enabled := True;
  end;
  if FCommentEdit <> nil then
  begin
    FCommentEdit.Visible := FCommentEdit.DataSource <> nil;
    FCommentEdit.Enabled := FCommentEdit.DataSource <> nil;
    if FCommentEdit.Visible then
    begin
      RememberTabStop(FCommentEdit);
      FCommentEdit.TabStop := True;
    end;
  end;
  if FReadOnlyDetails <> nil then FReadOnlyDetails.Visible := False;
  LadePersonenlisten;
  SetzeQuellenfelderLesend;
  EnsureEntwurfButtons;
  UpdatePersonEditability(Self);
  UpdateReadOnlyDetailVisuals;
end;

procedure TDetailsFrame.EnsureEntwurfButtons;
begin
  if FEntwurfBestaetigenButton = nil then
  begin
    FEntwurfBestaetigenButton := TButton.Create(Self);
    FEntwurfBestaetigenButton.Name := 'btnPersonBestaetigen';
    FEntwurfBestaetigenButton.Parent := Self;
    FEntwurfBestaetigenButton.Caption := 'Bestätigen';
    FEntwurfBestaetigenButton.OnClick := @EntwurfBestaetigenClick;
    FEntwurfBestaetigenButton.Anchors := [akRight, akBottom];
    FEntwurfBestaetigenButton.SetBounds(ClientWidth - 220,
      ClientHeight - 40, 100, 28);
  end;
  if FEntwurfAbbrechenButton = nil then
  begin
    FEntwurfAbbrechenButton := TButton.Create(Self);
    FEntwurfAbbrechenButton.Name := 'btnPersonAbbrechen';
    FEntwurfAbbrechenButton.Parent := Self;
    FEntwurfAbbrechenButton.Caption := 'Abbrechen';
    FEntwurfAbbrechenButton.OnClick := @EntwurfAbbrechenClick;
    FEntwurfAbbrechenButton.Anchors := [akRight, akBottom];
    FEntwurfAbbrechenButton.SetBounds(ClientWidth - 110,
      ClientHeight - 40, 100, 28);
  end;
  FEntwurfBestaetigenButton.Visible := True;
  FEntwurfAbbrechenButton.Visible := True;
  FEntwurfBestaetigenButton.BringToFront;
  FEntwurfAbbrechenButton.BringToFront;
end;

procedure TDetailsFrame.EntwurfBestaetigenClick(Sender: TObject);
begin
  try
    BeendePersonenEntwurf(True);
  except
    on E: Exception do
      MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TDetailsFrame.EntwurfAbbrechenClick(Sender: TObject);
begin
  BeendePersonenEntwurf(False);
end;

procedure TDetailsFrame.BeendePersonenEntwurf(AUebernehmen: Boolean);
var
  Entwurf: IPersonenEntwurf;
  VorherigeQuelle: TDataSource;
begin
  Entwurf := FEntwurf;
  if Entwurf = nil then Exit;
  if AUebernehmen then
    Entwurf.Bestaetigen
  else
    Entwurf.Verwerfen;
  VorherigeQuelle := FEntwurfVorherigeQuelle;
  FEntwurfVorherigeQuelle := nil;
  FEntwurf := nil;
  if VorherigeQuelle <> nil then
    BindReadOnlySelection(VorherigeQuelle)
  else
  begin
    if FCommentEdit <> nil then
    begin
      FCommentEdit.DataSource := nil;
      FCommentEdit.Visible := False;
    end;
    if FPersonSource <> nil then
    begin
      FPersonSource.DataSet := nil;
      UpdatePersonEditability(Self);
    end;
    if cmbWert10 <> nil then cmbWert10.Visible := False;
    if FNameEdit <> nil then FNameEdit.Visible := True;
    if FTitleEdit <> nil then FTitleEdit.Visible := True;
    UpdateReadOnlyDetailVisuals;
  end;
  if FEntwurfBestaetigenButton <> nil then
    FreeAndNil(FEntwurfBestaetigenButton);
  if FEntwurfAbbrechenButton <> nil then
    FreeAndNil(FEntwurfAbbrechenButton);
  if Assigned(FOnPersonenEntwurfBeendet) and
    not (csDestroying in ComponentState) then
    FOnPersonenEntwurfBeendet(Self);
end;

function TDetailsFrame.PersonenEntwurfAktiv: Boolean;
begin
  Result := (FEntwurf <> nil) and FEntwurf.Aktiv;
end;

procedure TDetailsFrame.FocusPrimaryField;
begin
  if not PersonenEntwurfAktiv then Exit;
  if (cmbWert10 <> nil) and cmbWert10.CanFocus then
    cmbWert10.SetFocus
  else if (dbeVornamen <> nil) and dbeVornamen.CanFocus then
    dbeVornamen.SetFocus;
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
    begin
      TDBEdit(Components[I]).ReadOnly := Schreibgeschuetzt;
      RestoreTabStop(TWinControl(Components[I]), not Schreibgeschuetzt);
    end
    else if Components[I] is TDBComboBox then
    begin
      TDBComboBox(Components[I]).ReadOnly := Schreibgeschuetzt;
      RestoreTabStop(TWinControl(Components[I]), not Schreibgeschuetzt);
    end
    else if Components[I] is TDBCheckBox then
    begin
      TDBCheckBox(Components[I]).ReadOnly := Schreibgeschuetzt;
      RestoreTabStop(TWinControl(Components[I]), not Schreibgeschuetzt);
    end;
  if FCommentEdit <> nil then
    FCommentEdit.ReadOnly := Schreibgeschuetzt;
  UpdateReadOnlyDetailVisuals;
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
  for I := 0 to ComponentCount - 1 do
    if (Components[I] is TDBEdit) or (Components[I] is TDBComboBox) or
       (Components[I] is TDBCheckBox) then
      RememberTabStop(TWinControl(Components[I]));
  for I := 0 to ControlCount - 1 do
  begin
    Controls[I].Visible := False;
    Controls[I].Enabled := False;
  end;
  FVisualControls := nil;

  AddControl(lblNr);
  AddControl(lblID);
  AddControl(lblName);
  AddControl(lblVornamen);
  AddControl(lblBeruf);
  AddControl(lblGeschlecht);
  AddControl(lblLebtein);
  AddControl(lblGeb);
  AddControl(lblGet);
  AddControl(lblTaufp);
  AddControl(lblGest);
  AddControl(lblTU);
  AddControl(lblBest);
  AddControl(lblWochentagBeerdigung);
  AddControl(lblWochentagTod);
  AddControl(lblWochentagTaufe);
  AddControl(lblWochentagGeburt);
  AddControl(lblAndereNamensschreibweisen);
  AddControl(shpWert4);
  shpWert4.Height := 2;
  AddControl(shpWert5);
  AddControl(lblBekenntnis);
  AddControl(lblQuellen);
  AddControl(lblRufname);
  AddControl(dbtNummer);

  AddEdit(dbeIDNR);
  AddCodeCombo(dbeBegtag);
  AddEdit(dbeBegmonat);
  AddEdit(dbeBegjahr);
  AddEdit(dbeTodesurs);
  AddEdit(dbeStjahr);
  AddEdit(dbeStmonat);
  AddCodeCombo(dbeSttag);
  AddEdit(dbeTaufpat);
  AddCodeCombo(dbeTauftag);
  AddEdit(dbeTaufmonat);
  AddEdit(dbeTaufjahr);
  AddEdit(dbeGebjahr);
  AddEdit(dbeGebmonat);
  AddCodeCombo(dbeGebtag);
  AddControl(dbeLebensort);
  dbeLebensort.Style := csDropDown;
  dbeLebensort.ReadOnly := True;
  dbeLebensort.TabStop := False;
  AddCodeCombo(dbeGeschlecht);
  AddEdit(dbeBeruf);
  AddEdit(dbeVornamen);
  AddEdit(dbeNamex);
  AddEdit(dbeRufname);

  AddCodeCombo(dbcReligion);
  AddControl(dbcLebt);
  dbcLebt.ReadOnly := True;
  dbcLebt.TabStop := False;

  AddCombo(cmbWert11, False);
  AddCombo(cmbWert12, False);
  AddCombo(cmbWert13, False);
  AddCombo(cmbWert14, False);
  AddCombo(cmbWert15, False);
  cmbWert11.Height := dbeBeruf.Height;
  cmbWert12.Height := dbeBeruf.Height;
  cmbWert13.Height := dbeBeruf.Height;
  cmbWert14.Height := dbeBeruf.Height;
  cmbWert15.Height := dbeBeruf.Height;
  AddControl(cmbWert16);
  cmbWert16.Style := csDropDown;
  cmbWert16.ReadOnly := True;
  cmbWert16.TabStop := False;
  AddControl(cmbWert17);
  cmbWert17.Style := csDropDown;
  cmbWert17.ReadOnly := True;
  cmbWert17.TabStop := False;
  AddControl(cmbWert18);
  cmbWert18.Style := csDropDown;
  cmbWert18.ReadOnly := True;
  cmbWert18.TabStop := False;
  AddControl(cmbWert19);
  cmbWert19.Style := csDropDown;
  cmbWert19.ReadOnly := True;
  cmbWert19.TabStop := False;
  cmbWert16.Height := dbeBeruf.Height;
  cmbWert17.Height := dbeBeruf.Height;
  cmbWert18.Height := dbeBeruf.Height;
  cmbWert19.Height := dbeBeruf.Height;

  FNameEdit := TTextHintEdit.Create(Self);
  FNameEdit.Name := 'ReadOnlyNameEdit';
  FNameEdit.Parent := Self;
  FNameEdit.Font.Assign(dbeVornamen.Font);
  FNameEdit.TextHint := 'Name eingeben';
  FNameEdit.ReadOnly := True;
  FNameEdit.TabStop := False;
  FNameEdit.SetBounds(cmbWert10.Left, cmbWert10.Top, cmbWert10.Width,
    dbeVornamen.Height);
  AddControl(FNameEdit);

  FTitleLabel := TLabel.Create(Self);
  FTitleLabel.Name := 'ReadOnlyTitleLabel';
  FTitleLabel.Parent := Self;
  FTitleLabel.Font.Assign(lblBeruf.Font);
  FTitleLabel.Caption := 'Titel';
  FTitleLabel.AutoSize := False;
  FTitleLabel.Transparent := True;
  FTitleLabel.SetBounds(dbeBeruf.Left + dbeBeruf.Width + 8,
    dbeBeruf.Top + 4, 60, lblBeruf.Height);
  AddControl(FTitleLabel);

  FTitleEdit := TTextHintEdit.Create(Self);
  FTitleEdit.Name := 'ReadOnlyTitleEdit';
  FTitleEdit.Parent := Self;
  FTitleEdit.Font.Assign(dbeBeruf.Font);
  FTitleEdit.Hint := 'Mehrere Titel mit Semikolon trennen; Semikolon im Titel als \; eingeben';
  FTitleEdit.ShowHint := True;
  FTitleEdit.TextHint := 'Titel eingeben';
  FTitleEdit.ReadOnly := True;
  FTitleEdit.TabStop := False;
  FTitleEdit.SetBounds(FTitleLabel.Left + FTitleLabel.Width + 8,
    dbeBeruf.Top, dbeRufname.Left + dbeRufname.Width -
    (FTitleLabel.Left + FTitleLabel.Width + 8), dbeBeruf.Height);
  AddControl(FTitleEdit);

  { Schreibbarer Titel-/Kommentar-Entwurf: In der lesenden Ansicht zeigt
    FTitleEdit den Text, im Entwurf uebernimmt das gebundene Referenzfeld
    dbeTitel dieselbe Flaeche. }
  FCommentEdit := TPersonenTitelEdit.Create(Self);
  FCommentEdit.Name := 'dbeTitel';
  FCommentEdit.Parent := Self;
  FCommentEdit.Font.Assign(dbeBeruf.Font);
  FCommentEdit.Hint :=
    'Mehrere Titel mit Semikolon trennen; Semikolon im Titel als \; eingeben';
  FCommentEdit.ShowHint := True;
  FCommentEdit.TextHint := 'Titel eingeben';
  FCommentEdit.DataField := 'Kommentar';
  FCommentEdit.Visible := False;
  FCommentEdit.SetBounds(FTitleEdit.Left, FTitleEdit.Top,
    FTitleEdit.Width, FTitleEdit.Height);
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
    dbtNummer.DataField := 'Nummer';
    dbtNummer.DataSource := ASource;
  end
  else
  begin
    dbtNummer.DataSource := nil;
    dbtNummer.Caption := '';
  end;

  BindDetailDBEdit(dbeIDNR, ASource, 'IDNR');
  BindDetailDBCombo(dbeBegtag, ASource, 'Begtag');
  BindDetailDBEdit(dbeBegmonat, ASource, 'Begmonat');
  BindDetailDBEdit(dbeBegjahr, ASource, 'Begjahr');
  BindDetailDBEdit(dbeTodesurs, ASource, 'Todesurs');
  BindDetailDBEdit(dbeStjahr, ASource, 'Stjahr');
  BindDetailDBEdit(dbeStmonat, ASource, 'Stmonat');
  BindDetailDBCombo(dbeSttag, ASource, 'Sttag');
  BindDetailDBEdit(dbeTaufpat, ASource, 'Taufpat');
  BindDetailDBCombo(dbeTauftag, ASource, 'Tauftag');
  BindDetailDBEdit(dbeTaufmonat, ASource, 'Taufmonat');
  BindDetailDBEdit(dbeTaufjahr, ASource, 'Taufjahr');
  BindDetailDBEdit(dbeGebjahr, ASource, 'Gebjahr');
  BindDetailDBEdit(dbeGebmonat, ASource, 'Gebmonat');
  BindDetailDBCombo(dbeGebtag, ASource, 'Gebtag');
  BindDetailDBCombo(dbeLebensort, ASource, 'Lebensort');
  BindDetailDBCombo(dbeGeschlecht, ASource, 'Geschlecht');
  BindDetailDBEdit(dbeBeruf, ASource, 'Beruf');
  BindDetailDBEdit(dbeVornamen, ASource, 'Vornamen');
  BindDetailDBEdit(dbeNamex, ASource, 'Namex');
  BindDetailDBEdit(dbeFamilienname, ASource, 'Namex');
  BindDetailDBEdit(dbeRufname, ASource, 'Rufname');

  BindDetailDBCombo(dbcReligion, ASource, 'Religion');
  BindDetailDBCombo(cmbWert16, ASource, 'Gebort');
  BindDetailDBCombo(cmbWert17, ASource, 'Taufort');
  BindDetailDBCombo(cmbWert18, ASource, 'Stort');
  BindDetailDBCombo(cmbWert19, ASource, 'Begort');
  cmbWert16.Height := dbeBeruf.Height;
  cmbWert17.Height := dbeBeruf.Height;
  cmbWert18.Height := dbeBeruf.Height;
  cmbWert19.Height := dbeBeruf.Height;

  if (ASource <> nil) and DetailHasField(ASource.DataSet, 'Lebt') then
  begin
    dbcLebt.DataField := 'Lebt';
    dbcLebt.DataSource := ASource;
  end
  else
  begin
    dbcLebt.DataSource := nil;
    dbcLebt.Checked := False;
  end;
end;

procedure TDetailsFrame.UpdateReadOnlyDetailVisuals;
var
  Data: TDataSet;
  Value: string;
begin
  if not FVisualsReady then Exit;
  Data := nil;
  if (FEntwurf <> nil) and FEntwurf.Aktiv and (FPersonSource <> nil) and
     (FPersonSource.DataSet <> nil) and FPersonSource.DataSet.Active then
    Data := FPersonSource.DataSet
  else if (FDetailsLink <> nil) and FDetailsLink.Active then
    Data := FDetailsLink.DataSet
  else if (FEntwurf = nil) and (FPersonSource <> nil) and
     (FPersonSource.DataSet <> nil) and FPersonSource.DataSet.Active then
    Data := FPersonSource.DataSet;
  if FNameEdit <> nil then
    FNameEdit.Text := DetailFieldText(Data, 'Name');
  if FTitleEdit <> nil then
    FTitleEdit.Text := DetailFieldText(Data, 'Kommentar');
  if cmbWert11 <> nil then cmbWert11.Text := DetailFieldText(Data, 'Quelle');
  if cmbWert12 <> nil then cmbWert12.Text := DetailFieldText(Data, 'Quelleg');
  if cmbWert13 <> nil then cmbWert13.Text := DetailFieldText(Data, 'Quellet');
  if cmbWert14 <> nil then cmbWert14.Text := DetailFieldText(Data, 'Quelles');
  if cmbWert15 <> nil then cmbWert15.Text := DetailFieldText(Data, 'Quelleb');
  if (dbcLebt <> nil) and (dbcLebt.DataSource = nil) then
  begin
    Value := Trim(DetailFieldText(Data, 'Lebt'));
    dbcLebt.Checked := SameText(Value, 'j') or (Value = '1') or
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
  if FCommentEdit <> nil then
  begin
    FCommentEdit.DataSource := nil;
    FCommentEdit.Visible := False;
  end;
  if cmbWert10 <> nil then cmbWert10.Visible := False;
  FDetailsLink.OnChange := nil;
  try
    FDetailsLink.DataSource := ASource;
    SetReadOnlyVisualsVisible(ASource <> nil);
    ConfigureReadOnlyDetailFields(ASource);
    LadePersonenlisten;
  finally
    FDetailsLink.OnChange := @UpdateReadOnlyDetails;
  end;
  UpdateReadOnlyDetails(Self);
end;

procedure TDetailsFrame.BindParentNavigation(AModule: TDataModule2);
var
  Panel: TPanel;
  FatherButton, MotherButton: TButton;
  RowHeight: Integer;
begin
  if (AModule = nil) or (FDetailsLink = nil) or (FDetailsLink.DataSource = nil) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FParentModule <> nil then
  begin
    AModule.InvalidateConfiguredParentCache;
    FParentModule.RemoveFreeNotification(Self);
  end;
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
    Name, BirthYear, DeathYear, Beruf, Ort: string;
  begin
    case ParentInfo.Status of
      cprFound:
        begin
          ErzeugePersonenKursbezeichnung(ParentInfo.Surname,
            ParentInfo.GivenNames, ParentInfo.Familienname,
            ParentInfo.BirthYear, ParentInfo.BaptismYear,
            ParentInfo.DeathYear, ParentInfo.BurialYear, ParentInfo.Beruf,
            ParentInfo.Lebensort, ParentInfo.Sterbeort,
            ParentInfo.Geburtsort, Name, BirthYear, DeathYear, Beruf, Ort);
          Result := Trim(IntToStr(ParentInfo.Number) + ' ' + Name) +
            PersonenKursZusatz(BirthYear, DeathYear, Beruf, Ort);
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

procedure TDetailsFrame.PersonenDatumJahrVerlassen(Sender: TObject);
begin
  if Sender = dbeGebjahr then
  begin
    UpdateDetailWeekday(lblWochentagGeburt, dbeGebtag.Text,
      dbeGebmonat.Text, dbeGebjahr.Text);
    ValidateDetailDate(dbeGebtag.Text, dbeGebmonat.Text, dbeGebjahr.Text);
  end
  else if Sender = dbeTaufjahr then
  begin
    UpdateDetailWeekday(lblWochentagTaufe, dbeTauftag.Text,
      dbeTaufmonat.Text, dbeTaufjahr.Text);
    ValidateDetailDate(dbeTauftag.Text, dbeTaufmonat.Text, dbeTaufjahr.Text);
  end
  else if Sender = dbeStjahr then
  begin
    UpdateDetailWeekday(lblWochentagTod, dbeSttag.Text,
      dbeStmonat.Text, dbeStjahr.Text);
    ValidateDetailDate(dbeSttag.Text, dbeStmonat.Text, dbeStjahr.Text);
  end
  else if Sender = dbeBegjahr then
  begin
    UpdateDetailWeekday(lblWochentagBeerdigung, dbeBegtag.Text,
      dbeBegmonat.Text, dbeBegjahr.Text);
    ValidateDetailDate(dbeBegtag.Text, dbeBegmonat.Text, dbeBegjahr.Text);
  end;
end;

procedure TDetailsFrame.GeschlechtVerlassen(Sender: TObject);
begin
  if (dbeGeschlecht.Text <> '') and
    ((Length(dbeGeschlecht.Text) <> 1) or
     (Pos(UpperCase(dbeGeschlecht.Text), 'MWDX') = 0)) then
    ShowMessage('Geschlecht: ' + dbeGeschlecht.Text + '  Okay ?');
end;

procedure TDetailsFrame.DBComboBox7Exit(Sender: TObject);
begin
  { Die Bekenntnis-ComboBox schreibt ausschliesslich ueber ihre lokale
    DataSource in das aktive DataSet. Ein direkter Feldzugriff auf das
    Datenmodul ist nicht zulaessig; die Pruefung bleibt lokale View-Aufgabe. }
  if (FPersonSource = nil) or (FPersonSource.DataSet = nil) or
     not FPersonSource.DataSet.Active or
     not FPersonSource.DataSet.CanModify then Exit;
  if Trim(dbcReligion.Text) = '' then Exit;
end;

procedure TDetailsFrame.VerbindungsartGeaendert(Sender: TObject);
var
  parentForm: TCustomForm;
begin
  parentForm := GetParentForm(Self);
  if parentForm = nil then
    raise EInvalidOperation.Create(
      'The details frame must belong to a form before changing focus.');
  parentForm.ActiveControl := edtWert4;
end;

procedure TDetailsFrame.VerbindungsartVerlassen(Sender: TObject);
begin
  if Pos('heschl', cmbWert5.Text) > 0 then
    cmbWert5.Text := 'Eheschliessung';

  if Pos('dere Bez', cmbWert5.Text) > 0 then
    cmbWert5.Text := 'andere Beziehung';
end;

procedure TDetailsFrame.BerufVerlassen(Sender: TObject);
begin
end;

procedure TDetailsFrame.VornamenVerlassen(Sender: TObject);
begin
end;

procedure TDetailsFrame.EheEntwurfsortVerlassen(Sender: TObject);
begin
end;

procedure TDetailsFrame.ComboBox1KeyPress(Sender: TObject;
  var Key: Char);
begin
  if Key = #0 then ;
end;

procedure TDetailsFrame.NameOderOrtVerlassen(Sender: TObject);
begin
  { Im Personenentwurf entspricht der Namens-Exit dem Setzen des
    Entwurfsnamens in der Referenz. Der Schreibpfad bleibt die lokale
    DataSource des Entwurfs. }
  if PersonenEntwurfAktiv and (Sender = cmbWert10) and
     (FPersonSource <> nil) and (FPersonSource.DataSet <> nil) and
     FPersonSource.DataSet.Active then
    FPersonSource.DataSet.CheckBrowseMode;
end;

procedure TDetailsFrame.QuellenfeldVerlassen(Sender: TObject);
begin
end;

end.
