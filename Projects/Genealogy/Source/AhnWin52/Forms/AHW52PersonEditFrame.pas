unit AHW52PersonEditFrame;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, LCLType, Forms, Controls, ComCtrls, ExtCtrls, StdCtrls,
  Grids, DbCtrls, DBGrids, DB, GenealogyDataModule,
  GenealogyDataModuleAccess;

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

  TAHW52PersonEditFrame = class(TFrame)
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
    DBEdit2: TDBEdit;
    DBEdit3: TDBEdit;
    StringGrid1: TStringGrid;
    StringGrid2: TStringGrid;
    DBEdit5: TDBEdit;
    DBEdit6: TDBEdit;
    Edit1: TEdit;
    DBEdit7: TDBEdit;
    DBEdit8: TDBEdit;
    DBEdit9: TDBEdit;
    DBEdit10: TDBEdit;
    DBEdit12: TDBEdit;
    DBEdit13: TDBEdit;
    DBEdit14: TDBEdit;
    DBEdit16: TDBEdit;
    DBEdit17: TDBEdit;
    DBEdit18: TDBEdit;
    DBEdit20: TDBEdit;
    DBEdit21: TDBEdit;
    DBEdit22: TDBEdit;
    DBEdit4: TDBEdit;
    DBCheckBox1: TDBCheckBox;
    UpDown1: TUpDown;
    DBEdit69: TDBEdit;
    DBComboBox2: TDBComboBox;
    DBGrid3: TDBGrid;
    DBComboBox3: TDBComboBox;
    ComboBox4: TComboBox;
    ComboBox6: TComboBox;
    ComboBox7: TComboBox;
    ComboBox8: TComboBox;
    ComboBox9: TComboBox;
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
    FChildrenClickRow: Integer;
    FSelectingChild: Boolean;
    FPersonContext: TMemo;
    function GetReadOnlyChildrenMode: Boolean;
    procedure ClearChildren;
    procedure UpdateReadOnlyChildren(Sender: TObject);
    procedure UpdatePersonContext;
    procedure SelectChild(ARow: Integer);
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
    destructor Destroy; override;
    procedure SetGenealogyDataModule(
      const ADataModule: IGenealogyDataModule);
    procedure BindReadOnlyChildren(ASource: TDataSource;
      AModule: TGenealogyDataModule);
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
  end;

function FormatReadOnlyPersonContext(ADataSet: TDataSet): string;

implementation

uses
  AHW52LegacySharedState;

{$R *.lfm}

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

destructor TAHW52PersonEditFrame.Destroy;
begin
  if FChildrenModule <> nil then FChildrenModule.RemoveFreeNotification(Self);
  FreeAndNil(FChildrenLink);
  inherited Destroy;
end;

procedure TAHW52PersonEditFrame.Notification(AComponent: TComponent;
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

procedure TAHW52PersonEditFrame.SetGenealogyDataModule(
  const ADataModule: IGenealogyDataModule);
begin
  FGenealogyDataModule := ADataModule;
end;

function TAHW52PersonEditFrame.GetReadOnlyChildrenMode: Boolean;
begin
  Result := FChildrenLink <> nil;
end;

procedure TAHW52PersonEditFrame.ClearChildren;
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

procedure TAHW52PersonEditFrame.BindReadOnlyChildren(ASource: TDataSource;
  AModule: TGenealogyDataModule);
var
  I, LineHeight: Integer;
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
    for I := 0 to ControlCount - 1 do
      if (Controls[I] <> StringGrid2) and (Controls[I] <> Label7) then
      begin
        Controls[I].Enabled := False;
        Controls[I].Visible := False;
      end;
    LineHeight := Abs(Screen.MenuFont.Height);
    if LineHeight < 12 then LineHeight := 16;
    FPersonContext := TMemo.Create(Self);
    FPersonContext.Name := 'ReadOnlyPersonContext';
    FPersonContext.Parent := Self;
    FPersonContext.Font.Assign(Screen.MenuFont);
    FPersonContext.ReadOnly := True;
    FPersonContext.ScrollBars := ssAutoVertical;
    FPersonContext.SetBounds(LineHeight, LineHeight, StringGrid2.Width,
      LineHeight * 7);
    FPersonContext.TabOrder := 0;
    Label7.Font.Assign(Screen.MenuFont);
    Label7.AutoSize := True;
    Label7.Left := FPersonContext.Left;
    Label7.Top := FPersonContext.Top + FPersonContext.Height + LineHeight;
    StringGrid2.Left := FPersonContext.Left;
    StringGrid2.Top := Label7.Top + Label7.Height + LineHeight div 2;
    StringGrid2.TabOrder := 1;
    StringGrid2.Font.Assign(Screen.MenuFont);
    StringGrid2.TitleFont.Assign(Screen.MenuFont);
    StringGrid2.DefaultRowHeight := LineHeight * 3 div 2 + 4;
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
  end;
  FChildrenLink.DataSource := nil;
  if FChildrenModule <> nil then FChildrenModule.RemoveFreeNotification(Self);
  FChildrenModule := AModule;
  if AModule = nil then FGenealogyDataModule := nil;
  if FChildrenModule <> nil then FChildrenModule.FreeNotification(Self);
  FChildrenLink.DataSource := ASource;
  UpdateReadOnlyChildren(Self);
end;

procedure TAHW52PersonEditFrame.UpdatePersonContext;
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

procedure TAHW52PersonEditFrame.UpdateReadOnlyChildren(Sender: TObject);
var
  Status: TConfiguredChildrenStatus;
  FatherField, MotherField: TConfiguredChildFieldStatus;
  Children: TConfiguredChildren;
  Ambiguous: Boolean;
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
  UpdatePersonContext;
  ClearChildren;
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
          if Length(Children) > 0 then StringGrid2.RowCount := Length(Children) + 1;
          for I := 0 to High(Children) do
          begin
            StringGrid2.Cells[0, I + 1] := IntToStr(Children[I].Number);
            StringGrid2.Cells[1, I + 1] := Trim(Children[I].Surname + ' ' +
              Children[I].GivenNames);
            if Children[I].AsFather and Children[I].AsMother then
              Relation := 'Vater und Mutter'
            else if Children[I].AsFather then Relation := 'Vater'
            else Relation := 'Mutter';
            StringGrid2.Cells[2, I + 1] := Relation;
          end;
          FChildrenRows := Children;
        end;
    end;
  except
    ClearChildren;
    Label7.Caption := 'Kinderanzeige fehlgeschlagen.';
  end;
end;

procedure TAHW52PersonEditFrame.SelectChild(ARow: Integer);
var
  Number: LongInt;
  ResultCode: TConfiguredPersonNumberResult;
begin
  if FSelectingChild or (FChildrenLink = nil) then Exit;
  if (FChildrenModule = nil) or (FChildrenLink.DataSource = nil) then
  begin
    Label7.Caption := 'Kinder: Personenauswahl nicht verfügbar.';
    Exit;
  end;
  if (ARow < 1) or (ARow > Length(FChildrenRows)) then
  begin
    Label7.Caption := 'Keine Kinderzeile ausgewählt.';
    Exit;
  end;
  Number := FChildrenRows[ARow - 1].Number;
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

procedure TAHW52PersonEditFrame.ChildMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
  Bounds: TRect;
begin
  FChildrenClickRow := -1;
  if (Sender <> StringGrid2) or (Button <> mbLeft) then Exit;
  StringGrid2.MouseToCell(X, Y, Col, Row);
  if (Col >= 0) and (Row >= 1) and (Row <= Length(FChildrenRows)) then
  begin
    Bounds := StringGrid2.CellRect(Col, Row);
    if PtInRect(Bounds, Point(X, Y)) then FChildrenClickRow := Row;
  end;
end;

procedure TAHW52PersonEditFrame.ChildDblClick(Sender: TObject);
var
  Row: Integer;
begin
  if (FChildrenLink = nil) or (Sender <> StringGrid2) then Exit;
  Row := FChildrenClickRow;
  FChildrenClickRow := -1;
  if Row = StringGrid2.Row then SelectChild(Row);
end;

procedure TAHW52PersonEditFrame.ChildKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Sender = StringGrid2) and (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    SelectChild(StringGrid2.Row);
  end;
end;

function TAHW52PersonEditFrame.GetFatherSearchText: string;
begin
  Result := Edit1.Text;
end;

function TAHW52PersonEditFrame.GetMotherSearchText: string;
begin
  Result := Edit2.Text;
end;

procedure TAHW52PersonEditFrame.FocusControl(Target: TWinControl);
var
  parentForm: TCustomForm;
begin
  parentForm := GetParentForm(Self);
  if parentForm = nil then
    raise EInvalidOperation.Create(
      'The person-edit frame must belong to a form before changing focus.');
  parentForm.ActiveControl := Target;
end;

procedure TAHW52PersonEditFrame.RequirePlaceSearchGrid;
begin
  if (StringGrid5 = nil) or (StringGrid5.ColCount < 4) then
    raise EInvalidOperation.Create(
      'The place-search grid must provide four columns.');
end;

procedure TAHW52PersonEditFrame.FocusPrimaryField;
begin
  if ReadOnlyChildrenMode then
  begin
    if StringGrid2.CanFocus then FocusControl(StringGrid2);
  end
  else FocusControl(DBEdit2);
end;

procedure TAHW52PersonEditFrame.ShowSearchGrid;
begin
  if ReadOnlyChildrenMode then Exit;
  StringGrid5.Show;
end;

procedure TAHW52PersonEditFrame.ResetPlaceSearchGrid;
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

procedure TAHW52PersonEditFrame.SetPlaceSearchHeader(const Header: string);
begin
  RequirePlaceSearchGrid;

  StringGrid5.Cells[1, 0] := Header;
end;

procedure TAHW52PersonEditFrame.AppendPlaceSearchGridRow(const TextCol0,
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

procedure TAHW52PersonEditFrame.ShowProgress;
begin
  if ReadOnlyChildrenMode then Exit;
  Label18.Show;
  Label18.Caption := '0 %';
  Label18.Refresh;
  Label19.Show;
  Label19.Refresh;
end;

procedure TAHW52PersonEditFrame.AppendSearchGridRow(const TextCol0,
  TextCol1: string; var RowIndex: Integer);
begin
  Inc(RowIndex);
  StringGrid5.RowCount := StringGrid5.RowCount + 1;
  StringGrid5.Cells[0, RowIndex] := TextCol0;
  StringGrid5.Cells[1, RowIndex] := TextCol1;
end;

procedure TAHW52PersonEditFrame.DBNavigator1BeforeAction(Sender: TObject; Button: TDBNavButtonType);
begin
  if ReadOnlyChildrenMode then Exit;
  if Assigned(FOnSaveRequested) then
    FOnSaveRequested(Sender);
end;

procedure TAHW52PersonEditFrame.DBNavigator1Click(Sender: TObject; Button: TDBNavButtonType);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit2Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit3Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.StringGrid1DblClick(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.StringGrid2DblClick(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit6Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.Edit1DblClick(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit7Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit8Change(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit8Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit9Change(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit9Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit10Change(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit10Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit12Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit13Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit14Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit16Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit17Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit18Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit20Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit21Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit22Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBCheckBox1Exit(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  if FGenealogyDataModule = nil then
    raise EDataModuleInterfaceUnavailable.Create(
      'The genealogy data module interface has not been initialized.');
  FGenealogyDataModule.Table1.Refresh;
end;

procedure TAHW52PersonEditFrame.UpDown1Click(Sender: TObject; Button: TUDBtnType);
begin
end;

procedure TAHW52PersonEditFrame.DBEdit69Change(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  ResetPersonEditSearchState;
end;

procedure TAHW52PersonEditFrame.DBGrid3DblClick(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBGrid3Exit(Sender: TObject);
begin
  if ReadOnlyChildrenMode then Exit;
  DBGrid3.Visible := False;
  Label81.Visible := False;
  FocusControl(DBComboBox3);
end;

procedure TAHW52PersonEditFrame.DBGrid3KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if ReadOnlyChildrenMode then Exit;
  if Key = VK_ESCAPE then
  begin
    DBComboBox3.Text := '';
    DBGrid3.Visible := False;
    Label81.Visible := False;
    FocusControl(DBComboBox3);
  end;
end;

procedure TAHW52PersonEditFrame.DBComboBox3Change(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.DBComboBox3Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.ComboBox4DblClick(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.ComboBox4Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.StringGrid5DblClick(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.StringGrid5KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    StringGrid5.Visible := False;
end;

procedure TAHW52PersonEditFrame.StringGrid5MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
end;

procedure TAHW52PersonEditFrame.TabSheet2Enter(Sender: TObject);
begin
  if not ReadOnlyChildrenMode and Assigned(FOnHostAction) then
    FOnHostAction(Sender, peaTabSheet2Enter);
  if FChildrenLink <> nil then UpdateReadOnlyChildren(Self);
end;

procedure TAHW52PersonEditFrame.TabSheet2Exit(Sender: TObject);
begin
end;

procedure TAHW52PersonEditFrame.TabSheet2Show(Sender: TObject);
begin
  FocusPrimaryField;
end;

end.
