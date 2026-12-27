unit AHNBearbeiten;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, LCLType, Forms, Controls, ComCtrls,
  ExtCtrls, StdCtrls, Buttons, Grids, DbCtrls, DBGrids, DB, GenealogyDataModule,
  GenealogyDataModuleAccess, AHNTextHint, AHNCodeCombo, AHNAnzeigeVM,
  AHW52PictureGalleryContracts, AHW52PersonEditViewModel;

type
  TChildrenDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TPersonEditTabHostAction = (
    peaTabSheet2Enter);

  TPersonEditTabHostActionEvent = procedure(Sender: TObject;
    Action: TPersonEditTabHostAction) of object;

  TBearbeitenFrame = class(TFrame)
  published
    Shape3: TShape;
    Label1: TLabel;
    Label2: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Shape2: TShape;
    Label8: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    Label22: TLabel;
    Label23: TLabel;
    Label24: TLabel;
    Label25: TLabel;
    Label28: TLabel;
    Image1: TImage;
    Label3: TLabel;
    Label10: TLabel;
    Label4: TLabel;
    Label79: TLabel;
    DBText1: TDBText;
    Label80: TLabel;
    Label81: TLabel;
    Edit7: TEdit;
    Memo1: TMemo;
    DBNavigator1: TDBNavigator;
    DBEdit2: TTextHintDBEdit;
    DBEdit3: TTextHintDBEdit;
    StringGrid1: TStringGrid;
    StringGrid2: TStringGrid;
    DBEdit5: TTextHintDBEdit;
    DBEdit6: TTextHintDBEdit;
    Edit1: TEdit;
    dbeGeschlecht: TGeschlechtComboBox;
    dbeGebtag: TDatumTagComboBox;
    DBEdit9: TTextHintDBEdit;
    DBEdit10: TTextHintDBEdit;
    dbeTauftag: TDatumTagComboBox;
    DBEdit13: TTextHintDBEdit;
    DBEdit14: TTextHintDBEdit;
    dbeSttag: TDatumTagComboBox;
    DBEdit17: TTextHintDBEdit;
    DBEdit18: TTextHintDBEdit;
    dbeBegtag: TDatumTagComboBox;
    DBEdit21: TTextHintDBEdit;
    DBEdit22: TTextHintDBEdit;
    DBEdit4: TTextHintDBEdit;
    DBCheckBox1: TDBCheckBox;
    UpDown1: TUpDown;
    DBEdit69: TDBEdit;
    dbcReligion: TReligionComboBox;
    DBGrid3: TDBGrid;
    dbcKistat: TAdoptionComboBox;
    ComboBox4: TComboBox;
    ComboBox6: TTextHintDBComboBox;
    ComboBox7: TTextHintDBComboBox;
    ComboBox8: TTextHintDBComboBox;
    ComboBox9: TTextHintDBComboBox;
    Edit11: TEdit;
    StringGrid5: TStringGrid;
    Edit2: TEdit;
    procedure DBNavigator1BeforeAction(Sender: TObject; Button: TDBNavButtonType);
    procedure DBNavigator1Click(Sender: TObject; Button: TDBNavButtonType);
    procedure DBEdit2Exit(Sender: TObject);
    procedure DBEdit3Exit(Sender: TObject);
    procedure StringGrid1DblClick(Sender: TObject);
    procedure StringGrid2DblClick(Sender: TObject);
    procedure DBEdit5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure DBEdit6Exit(Sender: TObject);
    procedure Edit1DblClick(Sender: TObject);
    procedure DBEdit7Exit(Sender: TObject);
    procedure DBEdit8Change(Sender: TObject);
    procedure DBEdit8Exit(Sender: TObject);
    procedure DBEdit9Change(Sender: TObject);
    procedure DBEdit9Exit(Sender: TObject);
    procedure DBEdit10Change(Sender: TObject);
    procedure DBEdit10Exit(Sender: TObject);
    procedure DBEdit12Exit(Sender: TObject);
    procedure DBEdit13Exit(Sender: TObject);
    procedure DBEdit14Exit(Sender: TObject);
    procedure DBEdit16Exit(Sender: TObject);
    procedure DBEdit17Exit(Sender: TObject);
    procedure DBEdit18Exit(Sender: TObject);
    procedure DBEdit20Exit(Sender: TObject);
    procedure DBEdit21Exit(Sender: TObject);
    procedure DBEdit22Exit(Sender: TObject);
    procedure DBCheckBox1Exit(Sender: TObject);
    procedure UpDown1Click(Sender: TObject; Button: TUDBtnType);
    procedure DBEdit69Change(Sender: TObject);
    procedure DBGrid3DblClick(Sender: TObject);
    procedure DBGrid3Exit(Sender: TObject);
    procedure DBGrid3KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DBComboBox3Change(Sender: TObject);
    procedure DBComboBox3Exit(Sender: TObject);
    procedure ComboBox4DblClick(Sender: TObject);
    procedure ComboBox4Exit(Sender: TObject);
    procedure StringGrid5DblClick(Sender: TObject);
    procedure StringGrid5KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure StringGrid5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure TabSheet2Enter(Sender: TObject);
    procedure TabSheet2Exit(Sender: TObject);
    procedure TabSheet2Show(Sender: TObject);
  private
    FOnHostAction: TPersonEditTabHostActionEvent;
    FOnSaveRequested: TNotifyEvent;
    FChildrenLink: TChildrenDataLink;
    FChildrenModule: TGenealogyDataModule;
    FGenealogyDataModule: IGenealogyDataModule;
    FChildrenRows: TConfiguredChildren;
    FPartnerships: TConfiguredPartnerships;
    FChildrenClickRow: Integer;
    FSelectingChild: Boolean;
    FPersonContext: TMemo;
    FNameEdit: TEdit;
    FAdoptFatherEdit, FAdoptMotherEdit: TEdit;
    FChildGrid: TStringGrid;
    FChildCaption: TLabel;
    FListCloseButton: TSpeedButton;
    FListNumbers: array of LongInt;
    FListClickRow: Integer;
    FVisualsReady: Boolean;
    FParentTotalWidth, FParentHalfWidth: Integer;
    FEditImages: TAHW52EditPictureImages;
    FImageIndex, FImagePersonNumber: LongInt;
    FImageLoaded: Boolean;
    FViewModel: TAHW52PersonEditViewModel;
    procedure OpenJumpTarget(ANumber: LongInt);
    procedure OpenParentJump(AIndex: Integer);
    procedure OpenPartnershipJump(ARow: Integer);
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure StringGrid1KeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure UpdateReadOnlyPersonImage;
    procedure ClearReadOnlyPersonImage;
    procedure LoadReadOnlyImageEntry(AIndex: Integer);
    function GetReadOnlyChildrenMode: Boolean;
    procedure ClearChildren;
    procedure ClearVisualChildGrid;
    procedure SetupReadOnlyVisuals;
    procedure ConfigureReadOnlyFields(ASource: TDataSource);
    procedure UpdateReadOnlyVisualFields;
    procedure UpdateReadOnlyParentFields;
    procedure UpdateReadOnlyConnections;
    procedure UpdateReadOnlyChildren(Sender: TObject);
    procedure UpdatePersonContext;
    procedure LayoutReadOnlyChildren;
    procedure AktualisiereSpaltenbreiten;
    procedure ReadOnlyChildrenResize(Sender: TObject);
    procedure ListenCloseClick(Sender: TObject);
    procedure SelectRelativeRow(ARow: Integer);
    procedure ClearRelativesList;
    procedure SelectChild(AGrid: TStringGrid; ARow: Integer);
    procedure ChildMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ChildDblClick(Sender: TObject);
    procedure ChildKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function GetFatherSearchText: string;
    function GetMotherSearchText: string;
    procedure FocusControl(Target: TWinControl);
    procedure RequirePlaceSearchGrid;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetGenealogyDataModule(
      const ADataModule: IGenealogyDataModule);
    procedure BindReadOnlyChildren(ASource: TDataSource;
      AModule: TGenealogyDataModule);
    procedure ShowRelativesList(AMale: Boolean);
    procedure FocusPrimaryField;
    procedure ShowSearchGrid;
    procedure ResetPlaceSearchGrid;
    procedure SetPlaceSearchHeader(const Header: string);
    procedure AppendPlaceSearchGridRow(const TextCol0, TextCol1, TextCol2,
      TextCol3: string; var RowIndex: Integer);
    procedure ShowProgress;
    procedure AppendSearchGridRow(const TextCol0, TextCol1: string;
      var RowIndex: Integer);
    property OnHostAction: TPersonEditTabHostActionEvent
      read FOnHostAction write FOnHostAction;
    property OnSaveRequested: TNotifyEvent
      read FOnSaveRequested write FOnSaveRequested;
    property FatherSearchText: string read GetFatherSearchText;
    property MotherSearchText: string read GetMotherSearchText;
    property ReadOnlyChildrenMode: Boolean read GetReadOnlyChildrenMode;
    property ViewModel: TAHW52PersonEditViewModel read FViewModel;
  end;

function FormatReadOnlyPersonContext(ADataSet: TDataSet): string;

implementation

uses
  AHW52LegacySharedState;

{$R *.lfm}

function DataSetHasField(ADataSet: TDataSet; const AFieldName: string): Boolean;
begin
  Result := (ADataSet <> nil) and ADataSet.Active and
    (ADataSet.FindField(AFieldName) <> nil);
end;

function DataSetFieldText(ADataSet: TDataSet; const AFieldName: string): string;
var
  Field: TField;
  I: Integer;
begin
  Result := '';
  if not DataSetHasField(ADataSet, AFieldName) then Exit;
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

procedure BindReadOnlyDBEdit(AControl: TDBEdit; ASource: TDataSource;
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

procedure BindReadOnlyDBCombo(AControl: TDBComboBox; ASource: TDataSource;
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

function FormatReadOnlyParent(const AInfo: TConfiguredParentInfo): string;
begin
  case AInfo.Status of
    cprFound:
      begin
        Result := Trim(IntToStr(AInfo.Number) + ' ' + AInfo.Surname + ' ' +
          AInfo.GivenNames);
        if Result = '' then Result := IntToStr(AInfo.Number);
      end;
    cprNotFound: Result := IntToStr(AInfo.Number) + ' (nicht gefunden)';
    cprAmbiguous: Result := IntToStr(AInfo.Number) + ' (mehrdeutig)';
    cprInvalid: Result := '(ungültiger Verweis)';
    else Result := '';
  end;
end;

function FormatReadOnlyAdoptiveParent(
  const AInfo: TConfiguredParentInfo): string;
begin
  if AInfo.Status = cprFound then
    Result := 'A: ' + FormatReadOnlyParent(AInfo)
  else if AInfo.Number > 0 then
    Result := 'A: ' + IntToStr(AInfo.Number) + ' ?'
  else if AInfo.Status = cprInvalid then
    Result := 'A: (ungültiger Verweis)'
  else
    Result := '';
end;

function FormatReadOnlyPersonContext(ADataSet: TDataSet): string;
var
  Lines: TStringList;

  function FieldValue(const Name: string; IsNumber: Boolean): string;
  var
    Field: TField;
    I: Integer;
  begin
    Field := ADataSet.FindField(Name);
    if Field = nil then Exit('(Feld nicht verfügbar)');
    if IsNumber then
    begin
      if not (Field.DataType in [ftSmallint, ftInteger, ftWord, ftAutoInc,
        ftLargeint]) then Exit('(Feldtyp nicht unterstützt)');
    end
    else if not (Field is TStringField) then
      Exit('(Feldtyp nicht unterstützt)');
    if Field.IsNull then Exit('(nicht eingetragen)');
    Result := TrimRight(Field.AsString);
    if Result = '' then Exit('(nicht eingetragen)');
    if not IsNumber and (TStringField(Field).CodePage <> CP_UTF8) then
      for I := 1 to Length(Result) do
        if Ord(Result[I]) > 127 then
          Exit('(Zeichenkodierung nicht unterstützt)');
  end;

begin
  Lines := TStringList.Create;
  try
    Lines.Add('Ausgewählte Person (nur Lesen)');
    if (ADataSet = nil) or not ADataSet.Active or ADataSet.IsEmpty then
      Lines.Add('Keine Person ausgewählt.')
    else
    begin
      Lines.Add('Nummer: ' + FieldValue('Nummer', True));
      Lines.Add('Name: ' + FieldValue('Name', False));
      Lines.Add('Vornamen: ' + FieldValue('Vornamen', False));
    end;
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure TChildrenDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TChildrenDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

constructor TBearbeitenFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FViewModel := TAHW52PersonEditViewModel.Create;
end;

destructor TBearbeitenFrame.Destroy;
begin
  if FChildrenModule <> nil then FChildrenModule.RemoveFreeNotification(Self);
  FreeAndNil(FChildrenLink);
  FreeAndNil(FViewModel);
  inherited Destroy;
end;

procedure TBearbeitenFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FChildrenModule) then
  begin
    FChildrenModule := nil;
    FGenealogyDataModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlyChildren(Self);
  end;
end;

procedure TBearbeitenFrame.SetGenealogyDataModule(
  const ADataModule: IGenealogyDataModule);
begin
  FGenealogyDataModule := ADataModule;
  if (FChildrenLink <> nil) and not (csDestroying in ComponentState) then
    UpdateReadOnlyChildren(Self);
end;

function TBearbeitenFrame.GetReadOnlyChildrenMode: Boolean;
begin
  Result := FChildrenLink <> nil;
end;

procedure TBearbeitenFrame.ClearChildren;
var
  Col, Row: Integer;
begin
  FChildrenRows := nil;
  FChildrenClickRow := -1;
  for Row := 1 to StringGrid2.RowCount - 1 do
    for Col := 0 to StringGrid2.ColCount - 1 do
      StringGrid2.Cells[Col, Row] := '';
  StringGrid2.RowCount := 2;
end;

procedure TBearbeitenFrame.SetupReadOnlyVisuals;
var
  I, TotalWidth, HalfWidth: Integer;

  procedure ShowControl(C: TControl);
  begin
    if C <> nil then
    begin
      C.Visible := True;
      C.Enabled := True;
    end;
  end;

  procedure ShowEdit(C: TDBEdit);
  begin
    if C <> nil then
    begin
      ShowControl(C);
      C.ReadOnly := True;
      C.TabStop := False;
    end;
  end;

  procedure ShowCodeCombo(C: TCodeComboBox);
  begin
    if C <> nil then
    begin
      ShowControl(C);
      C.EintraegeAktualisieren;
      C.ReadOnly := True;
      C.TabStop := False;
    end;
  end;

  procedure ShowCombo(C: TDBComboBox; const AHint: string);
  begin
    if C <> nil then
    begin
      ShowControl(C);
      C.Style := csDropDown;
      C.ReadOnly := True;
      C.TabStop := False;
      C.TextHint := AHint;
      C.Height := DBEdit3.Height;
    end;
  end;

  procedure PrepareGrid(AGrid: TStringGrid; const AHint: string);
  begin
    AGrid.FixedCols := 0;
    AGrid.FixedRows := 0;
    AGrid.ColCount := 6;
    AGrid.RowCount := 1;
    AGrid.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine,
      goRowSelect];
    AGrid.Font.Assign(DBEdit3.Font);
    AGrid.TitleFont.Assign(DBEdit3.Font);
    AGrid.Color := clWindow;
    AGrid.ScrollBars := ssVertical;
    AGrid.PopupMenu := nil;
    AGrid.Hint := AHint;
    AGrid.ShowHint := AHint <> '';
    AGrid.TabStop := False;
  end;

begin
  if FVisualsReady then Exit;
  FVisualsReady := True;
  for I := 0 to ControlCount - 1 do
  begin
    Controls[I].Visible := False;
    Controls[I].Enabled := False;
  end;

  ShowControl(Shape2);
  ShowControl(Shape3);
  ShowControl(Label1);
  ShowControl(Label2);
  ShowControl(Label3);
  ShowControl(Label4);
  ShowControl(Label5);
  ShowControl(Label6);
  ShowControl(Label8);
  ShowControl(Label10);
  ShowControl(Label11);
  ShowControl(Label12);
  ShowControl(Label13);
  ShowControl(Label15);
  ShowControl(Label16);
  ShowControl(Label17);
  ShowControl(Label28);
  ShowControl(Label80);
  Label10.Caption := 'Besitz /'#13#10'Hofname:';
  ShowControl(Edit1);
  Edit1.ReadOnly := True;
  Edit1.TabStop := True;
  Edit1.OnDblClick := @Edit1DblClick;
  Edit1.OnKeyDown := @EditKeyDown;
  ShowControl(Edit2);
  Edit2.ReadOnly := True;
  Edit2.TabStop := True;
  Edit2.OnDblClick := @Edit1DblClick;
  Edit2.OnKeyDown := @EditKeyDown;
  ShowControl(Image1);
  Image1.Stretch := True;
  Image1.Picture.Graphic := nil;
  UpDown1.Visible := False;
  UpDown1.Min := 0;
  UpDown1.Max := 100;
  UpDown1.Position := 0;
  UpDown1.OnClick := @UpDown1Click;
  FEditImages := nil;
  FImageIndex := -1;
  FImageLoaded := False;
  FImagePersonNumber := 0;
  ShowControl(DBText1);
  ShowControl(DBNavigator1);
  DBNavigator1.Options := [];
  DBNavigator1.VisibleButtons := [nbFirst, nbPrior, nbNext, nbLast];
  DBNavigator1.DataSource := nil;

  ShowEdit(DBEdit2);
  ShowEdit(DBEdit3);
  ShowEdit(DBEdit4);
  ShowEdit(DBEdit5);
  ShowEdit(DBEdit6);
  ShowCodeCombo(dbeGeschlecht);
  ShowCodeCombo(dbeGebtag);
  ShowEdit(DBEdit9);
  ShowEdit(DBEdit10);
  ShowCodeCombo(dbeTauftag);
  ShowEdit(DBEdit13);
  ShowEdit(DBEdit14);
  ShowCodeCombo(dbeSttag);
  ShowEdit(DBEdit17);
  ShowEdit(DBEdit18);
  ShowCodeCombo(dbeBegtag);
  ShowEdit(DBEdit21);
  ShowEdit(DBEdit22);

  ShowCodeCombo(dbcReligion);
  dbcReligion.TextHint := '';
  ShowCodeCombo(dbcKistat);
  ShowControl(DBCheckBox1);
  DBCheckBox1.ReadOnly := True;
  DBCheckBox1.TabStop := False;

  ShowCombo(ComboBox6, 'Geburtsort eingeben');
  ShowCombo(ComboBox7, 'Taufort eingeben');
  ShowCombo(ComboBox8, 'Sterbeort eingeben');
  ShowCombo(ComboBox9, 'Bestattungsort eingeben');

  ShowControl(StringGrid1);
  PrepareGrid(StringGrid1, 'Einfügen/entfernen mit rechter Maustaste');
  StringGrid1.TabStop := True;
  StringGrid1.OnDblClick := @StringGrid1DblClick;
  StringGrid1.OnKeyDown := @StringGrid1KeyDown;

  FNameEdit := TTextHintEdit.Create(Self);
  FNameEdit.Name := 'ReadOnlyNameEdit';
  FNameEdit.Parent := Self;
  FNameEdit.Font.Assign(ComboBox4.Font);
  FNameEdit.TextHint := 'Name eingeben';
  FNameEdit.ReadOnly := True;
  FNameEdit.TabStop := True;
  FNameEdit.SetBounds(ComboBox4.Left, ComboBox4.Top, ComboBox4.Width,
    DBEdit2.Height - 4);
  FNameEdit.Visible := True;

  TotalWidth := Shape3.Left + Shape3.Width - 4 - Edit1.Left;
  HalfWidth := (TotalWidth - 4) div 2;
  FParentTotalWidth := TotalWidth;
  FParentHalfWidth := HalfWidth;
  Edit1.Width := TotalWidth;
  Edit2.Width := TotalWidth;
  FAdoptFatherEdit := TEdit.Create(Self);
  FAdoptFatherEdit.Name := 'ReadOnlyAdoptFatherEdit';
  FAdoptFatherEdit.Parent := Self;
  FAdoptFatherEdit.Font.Assign(Edit1.Font);
  FAdoptFatherEdit.ReadOnly := True;
  FAdoptFatherEdit.TabStop := True;
  FAdoptFatherEdit.ShowHint := True;
  FAdoptFatherEdit.SetBounds(Edit1.Left + HalfWidth + 4, Edit1.Top,
    TotalWidth - HalfWidth - 4, Edit1.Height);
  FAdoptFatherEdit.OnDblClick := @Edit1DblClick;
  FAdoptFatherEdit.OnKeyDown := @EditKeyDown;
  FAdoptFatherEdit.Visible := False;
  FAdoptMotherEdit := TEdit.Create(Self);
  FAdoptMotherEdit.Name := 'ReadOnlyAdoptMotherEdit';
  FAdoptMotherEdit.Parent := Self;
  FAdoptMotherEdit.Font.Assign(Edit2.Font);
  FAdoptMotherEdit.ReadOnly := True;
  FAdoptMotherEdit.TabStop := True;
  FAdoptMotherEdit.ShowHint := True;
  FAdoptMotherEdit.SetBounds(Edit2.Left + HalfWidth + 4, Edit2.Top,
    TotalWidth - HalfWidth - 4, Edit2.Height);
  FAdoptMotherEdit.OnDblClick := @Edit1DblClick;
  FAdoptMotherEdit.OnKeyDown := @EditKeyDown;
  FAdoptMotherEdit.Visible := False;

  FChildCaption := TLabel.Create(Self);
  FChildCaption.Name := 'ReadOnlyChildCaption';
  FChildCaption.Parent := Self;
  FChildCaption.Font.Assign(Label7.Font);
  FChildCaption.AutoSize := True;
  FChildCaption.Caption := 'Keine Kinder';
  FChildCaption.SetBounds(Label7.Left, Label7.Top, Label7.Width, Label7.Height);
  FChildCaption.Visible := True;

  FChildGrid := TStringGrid.Create(Self);
  FChildGrid.Name := 'ReadOnlyChildGrid';
  FChildGrid.Parent := Self;
  FChildGrid.SetBounds(StringGrid2.Left, StringGrid2.Top, StringGrid2.Width,
    StringGrid2.Height);
  PrepareGrid(FChildGrid,
    'A = adoptiert; Entfernen von A und Umsortieren ergänzter Zeilen gesperrt');
  FChildGrid.DefaultRowHeight := DBEdit2.Height - 2;
  FChildGrid.TabStop := True;
  FChildGrid.OnMouseDown := @ChildMouseDown;
  FChildGrid.OnDblClick := @ChildDblClick;
  FChildGrid.OnKeyDown := @ChildKeyDown;
  FChildGrid.Visible := True;

  StringGrid5.FixedCols := 0;
  StringGrid5.FixedRows := 0;
  StringGrid5.ColCount := 4;
  StringGrid5.RowCount := 1;
  StringGrid5.Options := [goFixedVertLine, goFixedHorzLine, goVertLine,
    goHorzLine, goRangeSelect];
  StringGrid5.PopupMenu := nil;
  StringGrid5.Visible := False;

  FListCloseButton := TSpeedButton.Create(Self);
  FListCloseButton.Name := 'CloseRelativesButton';
  FListCloseButton.Parent := StringGrid5;
  FListCloseButton.Caption := 'X';
  FListCloseButton.Hint := 'Liste schließen';
  FListCloseButton.ShowHint := True;
  FListCloseButton.Flat := True;
  FListCloseButton.SetBounds(StringGrid5.ClientWidth - 24, 0, 24, 22);
  FListCloseButton.Anchors := [akTop, akRight];
  FListCloseButton.OnClick := @ListenCloseClick;
  FListCloseButton.Visible := True;

  FPersonContext := TMemo.Create(Self);
  FPersonContext.Name := 'ReadOnlyPersonContext';
  FPersonContext.Parent := Self;
  FPersonContext.Font.Assign(Screen.MenuFont);
  FPersonContext.ReadOnly := True;
  FPersonContext.ScrollBars := ssAutoVertical;
  FPersonContext.Visible := False;

  Label6.Caption := 'Keine Verbindung';
  Label7.Visible := False;
  Label7.Font.Assign(Screen.MenuFont);
  Label7.AutoSize := True;
  StringGrid2.Visible := False;
  StringGrid2.DefaultRowHeight := DBEdit2.Height - 2;
  StringGrid2.ColCount := 3;
  StringGrid2.RowCount := 2;
  StringGrid2.FixedCols := 0;
  StringGrid2.FixedRows := 1;
  StringGrid2.Cells[0, 0] := 'Nr.';
  StringGrid2.Cells[1, 0] := 'Name';
  StringGrid2.Cells[2, 0] := 'Elternverweis';
  StringGrid2.PopupMenu := nil;
  StringGrid2.ShowHint := False;
  StringGrid2.TabStop := True;
  StringGrid2.OnMouseDown := @ChildMouseDown;
  StringGrid2.OnDblClick := @ChildDblClick;
  StringGrid2.OnKeyDown := @ChildKeyDown;
  StringGrid2.Options := StringGrid2.Options - [goEditing, goRowMoving];
  OnResize := @ReadOnlyChildrenResize;
  LayoutReadOnlyChildren;
end;

procedure TBearbeitenFrame.BindReadOnlyChildren(ASource: TDataSource;
  AModule: TGenealogyDataModule);
begin
  if (ASource <> nil) and
    ((AModule = nil) or (ASource.DataSet = nil) or
     not ASource.DataSet.Active or ASource.AutoEdit or ASource.DataSet.CanModify) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FChildrenLink = nil then
  begin
    FChildrenLink := TChildrenDataLink.Create;
    FChildrenLink.ReadOnly := True;
    FChildrenLink.OnChange := @UpdateReadOnlyChildren;
    SetupReadOnlyVisuals;
  end;
  FChildrenLink.DataSource := nil;
  if FChildrenModule <> nil then FChildrenModule.RemoveFreeNotification(Self);
  FChildrenModule := AModule;
  if AModule = nil then FGenealogyDataModule := nil;
  if FChildrenModule <> nil then FChildrenModule.FreeNotification(Self);
  FChildrenLink.DataSource := ASource;
  ConfigureReadOnlyFields(ASource);
  UpdateReadOnlyChildren(Self);
end;

procedure TBearbeitenFrame.ConfigureReadOnlyFields(ASource: TDataSource);
begin
  if not FVisualsReady then Exit;
  ClearReadOnlyPersonImage;
  DBNavigator1.DataSource := ASource;
  DBNavigator1.Enabled := ASource <> nil;
  if (ASource <> nil) and DataSetHasField(ASource.DataSet, 'Nummer') then
  begin
    DBText1.DataField := 'Nummer';
    DBText1.DataSource := ASource;
  end
  else
  begin
    DBText1.DataSource := nil;
    DBText1.Caption := '';
  end;

  BindReadOnlyDBEdit(DBEdit2, ASource, 'Vornamen');
  BindReadOnlyDBEdit(DBEdit3, ASource, 'Beruf');
  BindReadOnlyDBEdit(DBEdit6, ASource, 'Hausname');
  BindReadOnlyDBCombo(dbeGeschlecht, ASource, 'Geschlecht');
  BindReadOnlyDBCombo(dbeGebtag, ASource, 'Gebtag');
  BindReadOnlyDBEdit(DBEdit9, ASource, 'Gebmonat');
  BindReadOnlyDBEdit(DBEdit10, ASource, 'Gebjahr');
  BindReadOnlyDBCombo(dbeTauftag, ASource, 'Tauftag');
  BindReadOnlyDBEdit(DBEdit13, ASource, 'Taufmonat');
  BindReadOnlyDBEdit(DBEdit14, ASource, 'Taufjahr');
  BindReadOnlyDBCombo(dbeSttag, ASource, 'Sttag');
  BindReadOnlyDBEdit(DBEdit17, ASource, 'Stmonat');
  BindReadOnlyDBEdit(DBEdit18, ASource, 'Stjahr');
  BindReadOnlyDBCombo(dbeBegtag, ASource, 'Begtag');
  BindReadOnlyDBEdit(DBEdit21, ASource, 'Begmonat');
  BindReadOnlyDBEdit(DBEdit22, ASource, 'Begjahr');
  BindReadOnlyDBEdit(DBEdit4, ASource, 'Alter');
  BindReadOnlyDBEdit(DBEdit5, ASource, 'IDNR');
  BindReadOnlyDBCombo(ComboBox6, ASource, 'Gebort');
  BindReadOnlyDBCombo(ComboBox7, ASource, 'Taufort');
  BindReadOnlyDBCombo(ComboBox8, ASource, 'Stort');
  BindReadOnlyDBCombo(ComboBox9, ASource, 'Begort');

  BindReadOnlyDBCombo(dbcReligion, ASource, 'Religion');
  BindReadOnlyDBCombo(dbcKistat, ASource, 'Kistat');

  if (ASource <> nil) and DataSetHasField(ASource.DataSet, 'Lebt') then
  begin
    DBCheckBox1.DataField := 'Lebt';
    DBCheckBox1.DataSource := ASource;
  end
  else
  begin
    DBCheckBox1.DataSource := nil;
    DBCheckBox1.Checked := False;
  end;
end;

procedure TBearbeitenFrame.UpdateReadOnlyVisualFields;
var
  Data: TDataSet;
begin
  if not FVisualsReady then Exit;
  Data := nil;
  if (FChildrenLink <> nil) and FChildrenLink.Active then
    Data := FChildrenLink.DataSet;
  if FNameEdit <> nil then
    FNameEdit.Text := DataSetFieldText(Data, 'Name');
  if (ComboBox6 <> nil) and (ComboBox6.DataSource = nil) then
    ComboBox6.Text := DataSetFieldText(Data, 'Gebort');
  if (ComboBox7 <> nil) and (ComboBox7.DataSource = nil) then
    ComboBox7.Text := DataSetFieldText(Data, 'Taufort');
  if (ComboBox8 <> nil) and (ComboBox8.DataSource = nil) then
    ComboBox8.Text := DataSetFieldText(Data, 'Stort');
  if (ComboBox9 <> nil) and (ComboBox9.DataSource = nil) then
    ComboBox9.Text := DataSetFieldText(Data, 'Begort');
  if (DBCheckBox1 <> nil) and (DBCheckBox1.DataSource = nil) then
    DBCheckBox1.Checked := SameText(Trim(DataSetFieldText(Data, 'Lebt')), 'j') or
      (Trim(DataSetFieldText(Data, 'Lebt')) = '1') or
      SameText(Trim(DataSetFieldText(Data, 'Lebt')), 'true');
  UpdateReadOnlyPersonImage;
end;

procedure TBearbeitenFrame.ClearReadOnlyPersonImage;
begin
  if Image1 <> nil then
    Image1.Picture.Graphic := nil;
  if UpDown1 <> nil then
    UpDown1.Visible := False;
  FEditImages := nil;
  FImageIndex := -1;
  FImageLoaded := False;
  FImagePersonNumber := 0;
end;

procedure TBearbeitenFrame.LoadReadOnlyImageEntry(AIndex: Integer);
var
  Factor: Extended;
  Stream: TMemoryStream;
begin
  if (Image1 = nil) or (AIndex < 0) or (AIndex >= Length(FEditImages)) then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  if (FEditImages[AIndex].ErrorMessage <> '') or
     (Length(FEditImages[AIndex].Content) = 0) then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  Stream := TMemoryStream.Create;
  try
    try
      Stream.WriteBuffer(FEditImages[AIndex].Content[0],
        Length(FEditImages[AIndex].Content));
      Stream.Position := 0;
      Image1.Picture.LoadFromStream(Stream);
      if Image1.Picture.Graphic is TJPEGImage then
      begin
        Factor := Image1.Height / Image1.Picture.Graphic.Height;
        Image1.Width := Round(Image1.Picture.Graphic.Width * Factor);
      end;
      FImageIndex := AIndex;
      FImageLoaded := True;
      if UpDown1 <> nil then
      begin
        UpDown1.Position := 0;
        UpDown1.Visible := True;
      end;
    except
      ClearReadOnlyPersonImage;
    end;
  finally
    Stream.Free;
  end;
end;

procedure TBearbeitenFrame.UpdateReadOnlyPersonImage;
var
  Data: TDataSet;
  Field: TField;
  Images: TAHW52EditPictureImages;
  Number: LongInt;
  I, InitialIndex: Integer;
  Valid: TAHW52EditPictureImages;

  function IsJpegName(const AName: string): Boolean;
  begin
    Result := SameText(ExtractFileExt(AName), '.jpg');
  end;

begin
  if (Image1 = nil) or not FVisualsReady then Exit;
  Data := nil;
  if (FChildrenLink <> nil) and FChildrenLink.Active then
    Data := FChildrenLink.DataSet;
  if (Data = nil) or Data.IsEmpty or (FGenealogyDataModule = nil) then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  Field := Data.FindField('Nummer');
  if (Field = nil) or Field.IsNull then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  Number := Field.AsLargeInt;
  if Number <= 0 then
  begin
    ClearReadOnlyPersonImage;
    Exit;
  end;
  if FImageLoaded and (FImagePersonNumber = Number) then Exit;
  Images := nil;
  try
    Images := FGenealogyDataModule.ReadConfiguredPersonEditPictures(Number);
  except
    Images := nil;
  end;
  Valid := nil;
  for I := 0 to High(Images) do
    if (Images[I].ErrorMessage = '') and (Length(Images[I].Content) > 0) then
    begin
      SetLength(Valid, Length(Valid) + 1);
      Valid[High(Valid)] := Images[I];
    end;
  FEditImages := Valid;
  FImagePersonNumber := Number;
  if Length(FEditImages) = 0 then
  begin
    FImageLoaded := False;
    FImageIndex := -1;
    Image1.Picture.Graphic := nil;
    if UpDown1 <> nil then UpDown1.Visible := False;
    Exit;
  end;
  InitialIndex := 0;
  for I := 0 to High(FEditImages) do
    if IsJpegName(FEditImages[I].DisplayName) then
    begin
      InitialIndex := I;
      Break;
    end;
  LoadReadOnlyImageEntry(InitialIndex);
end;

procedure TBearbeitenFrame.UpdateReadOnlyParentFields;
var
  Father, Mother, AdoptFather, AdoptMother: TConfiguredParentInfo;
  AdoptStatus: TConfiguredParentResult;

  procedure SetBiologicalWidths;
  begin
    if Edit1 <> nil then Edit1.Width := FParentTotalWidth;
    if Edit2 <> nil then Edit2.Width := FParentTotalWidth;
    if (FAdoptFatherEdit <> nil) and FAdoptFatherEdit.Visible and
       (Edit1 <> nil) then
      Edit1.Width := FAdoptFatherEdit.Left - Edit1.Left - 4;
    if (FAdoptMotherEdit <> nil) and FAdoptMotherEdit.Visible and
       (Edit2 <> nil) then
      Edit2.Width := FAdoptMotherEdit.Left - Edit2.Left - 4;
    if (Edit1 <> nil) and (Edit1.Width < 60) then Edit1.Width := 60;
    if (Edit2 <> nil) and (Edit2.Width < 60) then Edit2.Width := 60;
  end;

begin
  if not FVisualsReady then Exit;
  if FViewModel <> nil then FViewModel.ElternSprungLeeren;
  if Edit1 <> nil then Edit1.Text := '';
  if Edit2 <> nil then Edit2.Text := '';
  if FAdoptFatherEdit <> nil then
  begin
    FAdoptFatherEdit.Text := '';
    FAdoptFatherEdit.Visible := False;
    FAdoptFatherEdit.Hint := '';
  end;
  if FAdoptMotherEdit <> nil then
  begin
    FAdoptMotherEdit.Text := '';
    FAdoptMotherEdit.Visible := False;
    FAdoptMotherEdit.Hint := '';
  end;
  SetBiologicalWidths;
  if (FChildrenModule = nil) or (FChildrenLink = nil) or
    (FChildrenLink.DataSource = nil) then Exit;
  try
    if not FChildrenModule.IsConfiguredPersonSelection(FChildrenLink.DataSource) then
      Exit;
    FChildrenModule.GetConfiguredParentDetails(FChildrenLink.DataSource,
      Father, Mother);
    Edit1.Text := FormatReadOnlyParent(Father);
    Edit2.Text := FormatReadOnlyParent(Mother);
    if FViewModel <> nil then
    begin
      FViewModel.SetzeElternSprung(0, Father.Number);
      FViewModel.SetzeElternSprung(1, Mother.Number);
    end;
    AdoptStatus := FChildrenModule.GetConfiguredAdoptiveParents(
      FChildrenLink.DataSource, AdoptFather, AdoptMother);
    if AdoptStatus = cprFound then
    begin
      if FViewModel <> nil then
      begin
        FViewModel.SetzeElternSprung(2, AdoptFather.Number);
        FViewModel.SetzeElternSprung(3, AdoptMother.Number);
      end;
      if FAdoptFatherEdit <> nil then
      begin
        FAdoptFatherEdit.Text := FormatReadOnlyAdoptiveParent(AdoptFather);
        FAdoptFatherEdit.Visible := AdoptFather.Number > 0;
        if FAdoptFatherEdit.Visible then
          FAdoptFatherEdit.Hint := 'Adoptivvater: ' + FAdoptFatherEdit.Text;
      end;
      if FAdoptMotherEdit <> nil then
      begin
        FAdoptMotherEdit.Text := FormatReadOnlyAdoptiveParent(AdoptMother);
        FAdoptMotherEdit.Visible := AdoptMother.Number > 0;
        if FAdoptMotherEdit.Visible then
          FAdoptMotherEdit.Hint := 'Adoptivmutter: ' + FAdoptMotherEdit.Text;
      end;
    end;
    SetBiologicalWidths;
  except
    Edit1.Text := '';
    Edit2.Text := '';
    if FAdoptFatherEdit <> nil then FAdoptFatherEdit.Visible := False;
    if FAdoptMotherEdit <> nil then FAdoptMotherEdit.Visible := False;
    SetBiologicalWidths;
  end;
end;

procedure TBearbeitenFrame.UpdateReadOnlyConnections;
var
  Status: TConfiguredPartnershipStatus;
  Partnerships: TConfiguredPartnerships;
  Zeilen: TAnzeigeVerbindungszeilen;
  I, J: Integer;
begin
  if not FVisualsReady then Exit;
  FPartnerships := nil;
  if FViewModel <> nil then FViewModel.VerbindungsSprungLeeren;
  for J := 0 to StringGrid1.ColCount - 1 do
    for I := 0 to StringGrid1.RowCount - 1 do
      StringGrid1.Cells[J, I] := '';
  StringGrid1.RowCount := 1;
  Label6.Caption := 'Keine Verbindung';
  if (FChildrenModule = nil) or (FChildrenLink = nil) or
    (FChildrenLink.DataSource = nil) then Exit;
  try
    Status := FChildrenModule.GetConfiguredPartnerships(
      FChildrenLink.DataSource, Partnerships);
    if (Status <> cpsAvailable) or (Length(Partnerships) = 0) then Exit;
    FPartnerships := Partnerships;
    Zeilen := TAnzeigeViewModel.Verbindungszeilen(Partnerships);
    StringGrid1.RowCount := Length(Partnerships);
    for I := 0 to High(Partnerships) do
    begin
      for J := 0 to 5 do
        StringGrid1.Cells[J, I] := Zeilen[I].Spalte[J];
      if (FViewModel <> nil) and (Partnerships[I].PartnerNumber > 0) then
        FViewModel.SetzeVerbindungsSprung(I, Partnerships[I].PartnerNumber);
    end;
    Label6.Caption := TAnzeigeViewModel.VerbindungenText(Length(Partnerships));
  except
    FPartnerships := nil;
    StringGrid1.RowCount := 1;
    Label6.Caption := 'Keine Verbindung';
  end;
end;

procedure TBearbeitenFrame.ReadOnlyChildrenResize(Sender: TObject);
begin
  LayoutReadOnlyChildren;
end;

procedure TBearbeitenFrame.LayoutReadOnlyChildren;
var
  LineHeight, Margin: Integer;
begin
  if FPersonContext = nil then Exit;
  LineHeight := Abs(Screen.MenuFont.Height);
  if LineHeight < 12 then LineHeight := 16;
  Margin := LineHeight;
  FPersonContext.SetBounds(Margin, Margin, ClientWidth - 2 * Margin,
    LineHeight * 7);
  if FPersonContext.Width < 120 then FPersonContext.Width := 120;
  Label7.Left := Margin;
  Label7.Top := FPersonContext.Top + FPersonContext.Height + LineHeight;
  StringGrid2.Left := Margin;
  StringGrid2.Top := Label7.Top + Label7.Height + LineHeight div 2;
  StringGrid2.Width := FPersonContext.Width;
  StringGrid2.Height := ClientHeight - StringGrid2.Top - Margin;
  if StringGrid2.Height < LineHeight * 4 then
    StringGrid2.Height := LineHeight * 4;
  if FChildGrid <> nil then
  begin
    FChildGrid.Width := ClientWidth - FChildGrid.Left - 8;
    if FChildGrid.Width < 200 then FChildGrid.Width := 200;
    FChildGrid.Height := ClientHeight - FChildGrid.Top - 8;
    if FChildGrid.Height < LineHeight * 4 then
      FChildGrid.Height := LineHeight * 4;
    if StringGrid1 <> nil then
    begin
      StringGrid1.Height := FChildGrid.Height;
      StringGrid1.Width := FChildGrid.Left - StringGrid1.Left - 4;
      if StringGrid1.Width < 200 then StringGrid1.Width := 200;
    end;
  end;
  AktualisiereSpaltenbreiten;
end;

procedure TBearbeitenFrame.AktualisiereSpaltenbreiten;
var
  RowHeight: Integer;
begin
  RowHeight := DBEdit2.Height - 2;
  if RowHeight < 12 then RowHeight := 12;
  if StringGrid1 <> nil then
  begin
    StringGrid1.DefaultRowHeight := RowHeight;
    StringGrid1.ColWidths[1] := Round(StringGrid1.Width * 1.3 / 10);
    StringGrid1.ColWidths[2] := Round(StringGrid1.Width * 4.5 / 10);
    StringGrid1.ColWidths[3] := Round(StringGrid1.Width * 1.1 / 10);
    StringGrid1.ColWidths[4] := Round(StringGrid1.Width * 1.1 / 10);
    StringGrid1.ColWidths[5] := Round(StringGrid1.Width * 1.4 / 10);
  end;
  if FChildGrid <> nil then
  begin
    FChildGrid.DefaultRowHeight := RowHeight;
    FChildGrid.ColWidths[1] := Round(FChildGrid.Width * 1.3 / 10);
    FChildGrid.ColWidths[2] := Round(FChildGrid.Width * 4.5 / 10);
    FChildGrid.ColWidths[3] := Round(FChildGrid.Width * 1.1 / 10);
    FChildGrid.ColWidths[4] := Round(FChildGrid.Width * 1.1 / 10);
    FChildGrid.ColWidths[5] := Round(FChildGrid.Width * 1.4 / 10);
  end;
end;

procedure TBearbeitenFrame.UpdatePersonContext;
begin
  if FPersonContext = nil then Exit;
  FPersonContext.Text := 'Personenauswahl nicht verfügbar.';
  if (FChildrenModule = nil) or (FChildrenLink = nil) then Exit;
  try
    if FChildrenModule.IsConfiguredPersonSelection(FChildrenLink.DataSource) then
      FPersonContext.Text := FormatReadOnlyPersonContext(FChildrenLink.DataSet);
  except
    FPersonContext.Text := 'Personenkontext konnte nicht gelesen werden.';
  end;
end;

procedure TBearbeitenFrame.ClearVisualChildGrid;
var
  Col, Row: Integer;
begin
  if FChildGrid = nil then Exit;
  for Row := 0 to FChildGrid.RowCount - 1 do
    for Col := 0 to FChildGrid.ColCount - 1 do
      FChildGrid.Cells[Col, Row] := '';
  FChildGrid.RowCount := 1;
  FChildGrid.ColWidths[0] := 9;
  if FChildCaption <> nil then FChildCaption.Caption := 'Keine Kinder';
end;

procedure TBearbeitenFrame.UpdateReadOnlyChildren(Sender: TObject);
var
  Status: TConfiguredChildrenStatus;
  FatherField, MotherField: TConfiguredChildFieldStatus;
  Children: TConfiguredChildren;
  AnzeigeZeilen: TAnzeigeKinderzeilen;
  Ambiguous, HatAdoptiv: Boolean;
  I: Integer;
  Relation: string;

  function FieldWarning(const FieldName: string;
    FieldStatus: TConfiguredChildFieldStatus): string;
  begin
    case FieldStatus of
      ccfMissing: Result := '; ' + FieldName + ' fehlt';
      ccfInvalid: Result := '; ' + FieldName + ' ungültig';
      else Result := '';
    end;
  end;

begin
  if FChildrenLink = nil then Exit;
  if FViewModel <> nil then FViewModel.KinderSprungLeeren;
  UpdatePersonContext;
  UpdateReadOnlyVisualFields;
  UpdateReadOnlyParentFields;
  UpdateReadOnlyConnections;
  ClearChildren;
  ClearVisualChildGrid;
  Label7.Caption := 'Kinder: Personenauswahl nicht verfügbar.';
  if FChildrenModule = nil then Exit;
  try
    Status := FChildrenModule.GetConfiguredChildren(FChildrenLink.DataSource,
      FatherField, MotherField, Children, Ambiguous);
    case Status of
      ccsNoPerson: Label7.Caption := 'Kinder: Keine Person ausgewählt.';
      ccsInvalidPerson: Label7.Caption := 'Kinder: Ungültige Personennummer.';
      ccsAmbiguousPerson: Label7.Caption := 'Kinder: Personennummer mehrdeutig.';
      ccsAvailable:
        begin
          Label7.Caption := 'Kinder (unvollständig): ' + IntToStr(Length(Children)) +
            FieldWarning('Vater', FatherField) + FieldWarning('Mutter', MotherField);
          if Ambiguous then Label7.Caption := Label7.Caption + '; Mehrdeutige ausgelassen';
          HatAdoptiv := False;
          for I := 0 to High(Children) do
            if Children[I].IsAdoptive then HatAdoptiv := True;
          if Length(Children) > 0 then
          begin
            StringGrid2.RowCount := Length(Children) + 1;
            FChildGrid.RowCount := Length(Children);
          end;
          AnzeigeZeilen := TAnzeigeViewModel.Kinderzeilen(Children,
            FPartnerships);
          for I := 0 to High(Children) do
          begin
            if FViewModel <> nil then
              FViewModel.SetzeKinderSprung(I, Children[I].Number);
            StringGrid2.Cells[0, I + 1] := IntToStr(Children[I].Number);
            StringGrid2.Cells[1, I + 1] := Trim(Children[I].Surname + ' ' +
              Children[I].GivenNames);
            if Children[I].AsFather and Children[I].AsMother then
              Relation := 'Vater und Mutter'
            else if Children[I].AsFather then Relation := 'Vater'
            else if Children[I].AsMother then Relation := 'Mutter'
            else if Children[I].IsAdoptive then Relation := 'Adoptivkind'
            else Relation := '';
            StringGrid2.Cells[2, I + 1] := Relation;
            FChildGrid.Cells[0, I] := AnzeigeZeilen[I].Spalte[0];
            FChildGrid.Cells[1, I] := AnzeigeZeilen[I].Spalte[1];
            FChildGrid.Cells[2, I] := AnzeigeZeilen[I].Spalte[2];
            FChildGrid.Cells[3, I] := AnzeigeZeilen[I].Spalte[3];
            FChildGrid.Cells[4, I] := AnzeigeZeilen[I].Spalte[4];
            FChildGrid.Cells[5, I] := AnzeigeZeilen[I].Spalte[5];
          end;
          if HatAdoptiv then FChildGrid.ColWidths[0] := 16
          else FChildGrid.ColWidths[0] := 9;
          if FChildCaption <> nil then
          begin
            if Length(Children) = 0 then FChildCaption.Caption := 'Keine Kinder'
            else if Length(Children) = 1 then FChildCaption.Caption := '1 Kind'
            else FChildCaption.Caption := IntToStr(Length(Children)) + ' Kinder';
          end;
          FChildrenRows := Children;
          if Length(Children) > 0 then FChildGrid.Row := 0;
          AktualisiereSpaltenbreiten;
        end;
    end;
  except
    ClearChildren;
    ClearVisualChildGrid;
    Label7.Caption := 'Kinderanzeige fehlgeschlagen.';
  end;
end;

procedure TBearbeitenFrame.ClearRelativesList;
var
  Col, Row: Integer;
begin
  FListNumbers := nil;
  FListClickRow := -1;
  if StringGrid5 = nil then Exit;
  for Col := 0 to StringGrid5.ColCount - 1 do
    for Row := 0 to StringGrid5.RowCount - 1 do
      StringGrid5.Cells[Col, Row] := '';
  StringGrid5.RowCount := 1;
  StringGrid5.Visible := False;
end;

procedure TBearbeitenFrame.ListenCloseClick(Sender: TObject);
begin
  if StringGrid5 <> nil then StringGrid5.Visible := False;
end;

procedure TBearbeitenFrame.ShowRelativesList(AMale: Boolean);
var
  Rows: TConfiguredRelativeRows;
  Status: TConfiguredParentResult;
  I: Integer;
begin
  if not FVisualsReady or (FChildrenLink = nil) or (FChildrenModule = nil) or
    (FChildrenLink.DataSource = nil) then Exit;
  ClearRelativesList;
  try
    Status := FChildrenModule.GetConfiguredRelatives(FChildrenLink.DataSource,
      AMale, Rows);
  except
    Exit;
  end;
  if (Status <> cprFound) or (Length(Rows) = 0) then Exit;
  SetLength(FListNumbers, Length(Rows));
  StringGrid5.RowCount := Length(Rows);
  for I := 0 to High(Rows) do
  begin
    FListNumbers[I] := Rows[I].Number;
    StringGrid5.Cells[0, I] := Rows[I].Column0;
    StringGrid5.Cells[1, I] := Rows[I].Column1;
    StringGrid5.Cells[2, I] := Rows[I].Column2;
    StringGrid5.Cells[3, I] := Rows[I].Column3;
  end;
  if StringGrid5.ClientWidth > 120 then
  begin
    StringGrid5.ColWidths[0] := StringGrid5.ClientWidth * 13 div 100;
    StringGrid5.ColWidths[1] := StringGrid5.ClientWidth * 53 div 100;
    StringGrid5.ColWidths[2] := StringGrid5.ClientWidth * 12 div 100;
    StringGrid5.ColWidths[3] := StringGrid5.ClientWidth -
      StringGrid5.ColWidths[0] - StringGrid5.ColWidths[1] -
      StringGrid5.ColWidths[2];
  end;
  FListClickRow := -1;
  StringGrid5.Visible := True;
  StringGrid5.BringToFront;
  StringGrid5.Row := 0;
  StringGrid5.Col := 0;
  if StringGrid5.CanFocus then StringGrid5.SetFocus;
  if FListCloseButton <> nil then FListCloseButton.BringToFront;
end;

procedure TBearbeitenFrame.SelectRelativeRow(ARow: Integer);
var
  Number: LongInt;
  ResultCode: TConfiguredPersonNumberResult;
begin
  if (ARow < 0) or (ARow >= Length(FListNumbers)) then Exit;
  Number := FListNumbers[ARow];
  if Number <= 0 then Exit;
  if (FChildrenModule = nil) or (FChildrenLink = nil) or
    (FChildrenLink.DataSource = nil) then Exit;
  try
    ResultCode := FChildrenModule.SelectConfiguredPersonNumber(
      FChildrenLink.DataSource, Number);
  except
    Exit;
  end;
  if ResultCode = cpnFound then
  begin
    StringGrid5.Visible := False;
    UpdateReadOnlyChildren(Self);
  end;
end;

procedure TBearbeitenFrame.SelectChild(AGrid: TStringGrid; ARow: Integer);
var
  Number: LongInt;
  ResultCode: TConfiguredPersonNumberResult;
  Index: Integer;
begin
  if FSelectingChild or (FChildrenLink = nil) then Exit;
  if (FChildrenModule = nil) or (FChildrenLink.DataSource = nil) then
  begin
    Label7.Caption := 'Kinder: Personenauswahl nicht verfügbar.';
    Exit;
  end;
  if AGrid = FChildGrid then Index := ARow else Index := ARow - 1;
  if (FViewModel = nil) or not FViewModel.KinderSprung(Index, Number) then
  begin
    Label7.Caption := 'Keine Kinderzeile ausgewählt.';
    Exit;
  end;
  FSelectingChild := True;
  try
    try
      ResultCode := FChildrenModule.SelectConfiguredPersonNumber(
        FChildrenLink.DataSource, Number);
      case ResultCode of
        cpnNotFound: Label7.Caption := 'Kindperson nicht gefunden.';
        cpnAmbiguous: Label7.Caption := 'Personennummer ist mehrfach vorhanden.';
        cpnUnavailable: Label7.Caption := 'Kinder: Personenauswahl nicht verfügbar.';
      end;
    except
      Label7.Caption := 'Kindernavigation fehlgeschlagen.';
    end;
  finally
    FSelectingChild := False;
  end;
end;

procedure TBearbeitenFrame.OpenJumpTarget(ANumber: LongInt);
var
  ResultCode: TConfiguredPersonNumberResult;
begin
  if (ANumber <= 0) or (FChildrenModule = nil) or (FChildrenLink = nil) or
     (FChildrenLink.DataSource = nil) then Exit;
  try
    ResultCode := FChildrenModule.SelectConfiguredPersonNumber(
      FChildrenLink.DataSource, ANumber);
  except
    Exit;
  end;
  if ResultCode = cpnFound then
    UpdateReadOnlyChildren(Self);
end;

procedure TBearbeitenFrame.OpenParentJump(AIndex: Integer);
var
  Number: LongInt;
begin
  if (FViewModel = nil) or not FViewModel.ElternSprung(AIndex, Number) then
    Exit;
  OpenJumpTarget(Number);
end;

procedure TBearbeitenFrame.OpenPartnershipJump(ARow: Integer);
var
  Number: LongInt;
begin
  if (FViewModel = nil) or not FViewModel.VerbindungsSprung(ARow, Number) then
    Exit;
  OpenJumpTarget(Number);
end;

procedure TBearbeitenFrame.EditKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key <> VK_RETURN) or (Shift <> []) then Exit;
  Key := 0;
  if Sender = Edit1 then OpenParentJump(0)
  else if Sender = Edit2 then OpenParentJump(1)
  else if Sender = FAdoptFatherEdit then OpenParentJump(2)
  else if Sender = FAdoptMotherEdit then OpenParentJump(3);
end;

procedure TBearbeitenFrame.StringGrid1KeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Sender = StringGrid1) and (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    OpenPartnershipJump(StringGrid1.Row);
  end;
end;

procedure TBearbeitenFrame.ChildMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
  Bounds: TRect;
  Grid: TStringGrid;
begin
  FChildrenClickRow := -1;
  if not (Sender is TStringGrid) or (Button <> mbLeft) then Exit;
  Grid := TStringGrid(Sender);
  if (Grid <> StringGrid2) and (Grid <> FChildGrid) then Exit;
  Grid.MouseToCell(X, Y, Col, Row);
  if Grid = FChildGrid then
  begin
    if (Col >= 0) and (Row >= 0) and (Row < Length(FChildrenRows)) then
    begin
      Bounds := Grid.CellRect(Col, Row);
      if PtInRect(Bounds, Point(X, Y)) then FChildrenClickRow := Row;
    end;
  end
  else if (Col >= 0) and (Row >= 1) and (Row <= Length(FChildrenRows)) then
  begin
    Bounds := Grid.CellRect(Col, Row);
    if PtInRect(Bounds, Point(X, Y)) then FChildrenClickRow := Row;
  end;
end;

procedure TBearbeitenFrame.ChildDblClick(Sender: TObject);
var
  Row: Integer;
  Grid: TStringGrid;
begin
  if (FChildrenLink = nil) or not (Sender is TStringGrid) then Exit;
  Grid := TStringGrid(Sender);
  if (Grid <> StringGrid2) and (Grid <> FChildGrid) then Exit;
  Row := FChildrenClickRow;
  FChildrenClickRow := -1;
  if Grid = FChildGrid then
  begin
    if Row < 0 then Row := Grid.Row;
    SelectChild(FChildGrid, Row);
  end
  else if Row = Grid.Row then SelectChild(StringGrid2, Row);
end;

procedure TBearbeitenFrame.ChildKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if ((Sender = StringGrid2) or (Sender = FChildGrid)) and
     (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    SelectChild(TStringGrid(Sender), TStringGrid(Sender).Row);
  end;
end;

function TBearbeitenFrame.GetFatherSearchText: string;
begin
  Result := Edit1.Text;
end;

function TBearbeitenFrame.GetMotherSearchText: string;
begin
  Result := Edit2.Text;
end;

procedure TBearbeitenFrame.FocusControl(Target: TWinControl);
var
  parentForm: TCustomForm;
begin
  parentForm := GetParentForm(Self);
  if parentForm = nil then
    raise EInvalidOperation.Create(
      'The person-edit frame must belong to a form before changing focus.');
  parentForm.ActiveControl := Target;
end;

procedure TBearbeitenFrame.RequirePlaceSearchGrid;
begin
  if (StringGrid5 = nil) or (StringGrid5.ColCount < 4) then
    raise EInvalidOperation.Create(
      'The place-search grid must provide four columns.');
end;

procedure TBearbeitenFrame.FocusPrimaryField;
begin
  if ReadOnlyChildrenMode then
  begin
    if (FNameEdit <> nil) and FNameEdit.CanFocus then FocusControl(FNameEdit)
    else if StringGrid2.CanFocus then FocusControl(StringGrid2);
  end
  else FocusControl(DBEdit2);
end;

procedure TBearbeitenFrame.ShowSearchGrid;
begin
  if ReadOnlyChildrenMode then Exit;
  StringGrid5.Show;
end;

procedure TBearbeitenFrame.ResetPlaceSearchGrid;
var
  rowIndex: Integer;
  columnIndex: Integer;
begin
  RequirePlaceSearchGrid;

  for rowIndex := StringGrid5.RowCount - 1 downto 0 do
    for columnIndex := 0 to 3 do
      StringGrid5.Cells[columnIndex, rowIndex] := '';
  StringGrid5.RowCount := 1;
end;

procedure TBearbeitenFrame.SetPlaceSearchHeader(const Header: string);
begin
  RequirePlaceSearchGrid;

  StringGrid5.Cells[1, 0] := Header;
end;

procedure TBearbeitenFrame.AppendPlaceSearchGridRow(const TextCol0,
  TextCol1, TextCol2, TextCol3: string; var RowIndex: Integer);
begin
  RequirePlaceSearchGrid;

  Inc(RowIndex);
  StringGrid5.RowCount := StringGrid5.RowCount + 1;
  StringGrid5.Cells[0, RowIndex] := TextCol0;
  StringGrid5.Cells[1, RowIndex] := TextCol1;
  StringGrid5.Cells[2, RowIndex] := TextCol2;
  StringGrid5.Cells[3, RowIndex] := TextCol3;
end;

procedure TBearbeitenFrame.ShowProgress;
begin
  if ReadOnlyChildrenMode then Exit;
  Label18.Show;
  Label18.Caption := '0 %';
  Label18.Refresh;
  Label19.Show;
  Label19.Refresh;
end;

procedure TBearbeitenFrame.AppendSearchGridRow(const TextCol0,
  TextCol1: string; var RowIndex: Integer);
begin
  Inc(RowIndex);
  StringGrid5.RowCount := StringGrid5.RowCount + 1;
  StringGrid5.Cells[0, RowIndex] := TextCol0;
  StringGrid5.Cells[1, RowIndex] := TextCol1;
end;

procedure TBearbeitenFrame.DBNavigator1BeforeAction(Sender: TObject; Button: TDBNavButtonType);
begin
  if ReadOnlyChildrenMode then Exit;
  if Assigned(FOnSaveRequested) then
    FOnSaveRequested(Sender);
end;

procedure TBearbeitenFrame.DBNavigator1Click(Sender: TObject; Button: TDBNavButtonType);
begin
end;

procedure TBearbeitenFrame.DBEdit2Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit3Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.StringGrid1DblClick(Sender: TObject);
begin
  if Sender <> StringGrid1 then Exit;
  OpenPartnershipJump(StringGrid1.Row);
end;

procedure TBearbeitenFrame.StringGrid2DblClick(Sender: TObject);
begin
  if Sender = StringGrid2 then SelectChild(StringGrid2, StringGrid2.Row);
end;

procedure TBearbeitenFrame.DBEdit5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
end;

procedure TBearbeitenFrame.DBEdit6Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.Edit1DblClick(Sender: TObject);
begin
  if Sender = Edit1 then OpenParentJump(0)
  else if Sender = Edit2 then OpenParentJump(1)
  else if Sender = FAdoptFatherEdit then OpenParentJump(2)
  else if Sender = FAdoptMotherEdit then OpenParentJump(3);
end;

procedure TBearbeitenFrame.DBEdit7Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit8Change(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit8Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit9Change(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit9Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit10Change(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit10Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit12Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit13Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit14Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit16Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit17Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit18Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit20Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit21Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBEdit22Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBCheckBox1Exit(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  if FGenealogyDataModule = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'The genealogy data module interface has not been initialized.');
  FGenealogyDataModule.PersonenTable.Refresh;
end;

procedure TBearbeitenFrame.UpDown1Click(Sender: TObject; Button: TUDBtnType);
var
  NewIndex: Integer;
begin
  if not ReadOnlyChildrenMode then Exit;
  if Length(FEditImages) = 0 then Exit;
  if Button = btNext then
  begin
    NewIndex := FImageIndex + 1;
    if NewIndex >= Length(FEditImages) then NewIndex := FImageIndex;
  end
  else
  begin
    NewIndex := FImageIndex - 1;
    if NewIndex < 0 then NewIndex := 0;
  end;
  if NewIndex <> FImageIndex then
    LoadReadOnlyImageEntry(NewIndex);
  if UpDown1 <> nil then UpDown1.Position := 0;
  if (FNameEdit <> nil) and FNameEdit.CanFocus then FNameEdit.SetFocus;
end;

procedure TBearbeitenFrame.DBEdit69Change(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  ResetPersonEditSearchState;
end;

procedure TBearbeitenFrame.DBGrid3DblClick(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBGrid3Exit(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  DBGrid3.Visible := False;
  Label81.Visible := False;
  FocusControl(dbcKistat);
end;

procedure TBearbeitenFrame.DBGrid3KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ReadOnlyChildrenMode then Exit;
  if Key = VK_ESCAPE then
  begin
    dbcKistat.Text := '';
    DBGrid3.Visible := False;
    Label81.Visible := False;
    FocusControl(dbcKistat);
  end;
end;

procedure TBearbeitenFrame.DBComboBox3Change(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.DBComboBox3Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.ComboBox4DblClick(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.ComboBox4Exit(Sender: TObject);
begin
end;

procedure TBearbeitenFrame.StringGrid5DblClick(Sender: TObject);
var
  Row: Integer;
begin
  if (Sender <> StringGrid5) or not StringGrid5.Visible then Exit;
  Row := FListClickRow;
  FListClickRow := -1;
  if Row < 0 then Row := StringGrid5.Row;
  SelectRelativeRow(Row);
end;

procedure TBearbeitenFrame.StringGrid5KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ReadOnlyChildrenMode then
  begin
    if Key = VK_RETURN then
    begin
      SelectRelativeRow(StringGrid5.Row);
      Key := 0;
    end;
    if StringGrid5.Visible then StringGrid5.Visible := False;
    Exit;
  end;
  if Key = VK_ESCAPE then
    StringGrid5.Visible := False;
end;

procedure TBearbeitenFrame.StringGrid5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
  Bounds: TRect;
begin
  FListClickRow := -1;
  if (Sender <> StringGrid5) or (Button <> mbLeft) then Exit;
  StringGrid5.MouseToCell(X, Y, Col, Row);
  if (Col >= 0) and (Row >= 0) and (Row < Length(FListNumbers)) then
  begin
    Bounds := StringGrid5.CellRect(Col, Row);
    if PtInRect(Bounds, Point(X, Y)) then FListClickRow := Row;
  end;
end;

procedure TBearbeitenFrame.TabSheet2Enter(Sender: TObject);
begin
  if not ReadOnlyChildrenMode and Assigned(FOnHostAction) then
    FOnHostAction(Sender, peaTabSheet2Enter);
  if FChildrenLink <> nil then UpdateReadOnlyChildren(Self);
end;

procedure TBearbeitenFrame.TabSheet2Exit(Sender: TObject);
begin
  if StringGrid5 <> nil then StringGrid5.Visible := False;
end;

procedure TBearbeitenFrame.TabSheet2Show(Sender: TObject);
begin
  FocusPrimaryField;
end;

end.
