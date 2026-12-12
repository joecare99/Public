unit AHW52RelationshipsFrame;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, Grids, DB,
  GenealogyDataModule;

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
    FModule: TGenealogyDataModule;
    FStatus: TLabel;
    FRows: TConfiguredPartnerships;
    FClickRow: Integer;
    FSelecting: Boolean;
    function GetReadOnlyMode: Boolean;
    procedure ClearRows;
    procedure UpdateReadOnlyPartnerships(Sender: TObject);
    procedure SelectPartner(ARow: Integer);
    procedure PartnerMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PartnerDblClick(Sender: TObject);
    procedure PartnerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TGenealogyDataModule);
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
    DBEdit35: TDBEdit;
    DBEdit36: TDBEdit;
    DBEdit37: TDBEdit;
    DBEdit38: TDBEdit;
    DBEdit39: TDBEdit;
    DBEdit41: TDBEdit;
    DBEdit45: TDBEdit;
    DBEdit46: TDBEdit;
    DBComboBox1: TDBComboBox;
    DBEdit61: TDBEdit;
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
  end;

implementation

{$R *.lfm}

uses SysUtils, Types, LCLType;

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
  if FModule <> nil then FModule.RemoveFreeNotification(Self);
  FreeAndNil(FLink);
  inherited Destroy;
end;

procedure TAHW52RelationshipsFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FModule) then
  begin
    FModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlyPartnerships(Self);
  end;
end;

procedure TAHW52RelationshipsFrame.ClearRows;
var
  Col, Row: Integer;
begin
  FRows := nil;
  FClickRow := -1;
  for Row := 1 to StringGrid3.RowCount - 1 do
    for Col := 0 to StringGrid3.ColCount - 1 do
      StringGrid3.Cells[Col, Row] := '';
  StringGrid3.RowCount := 2;
end;

function TAHW52RelationshipsFrame.GetReadOnlyMode: Boolean;
begin
  Result := FLink <> nil;
end;

procedure TAHW52RelationshipsFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TGenealogyDataModule);
var
  I, LineHeight: Integer;
  Heading: TLabel;
begin
  if (ASource <> nil) and
     ((AModule = nil) or (ASource.DataSet = nil) or
      not ASource.DataSet.Active or ASource.AutoEdit or ASource.DataSet.CanModify) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FLink = nil then
  begin
    FLink := TPartnershipDataLink.Create;
    FLink.ReadOnly := True;
    FLink.OnChange := @UpdateReadOnlyPartnerships;
    for I := 0 to ControlCount - 1 do
      if Controls[I] <> StringGrid3 then
      begin
        Controls[I].Visible := False;
        Controls[I].Enabled := False;
      end;
    LineHeight := Abs(Screen.MenuFont.Height);
    if LineHeight < 12 then LineHeight := 16;
    Heading := TLabel.Create(Self);
    Heading.Name := 'ReadOnlyPartnershipHeading';
    Heading.Parent := Self;
    Heading.Font.Assign(Screen.MenuFont);
    Heading.AutoSize := False;
    Heading.Height := LineHeight + 8;
    Heading.Caption := 'Partnerschaften (unvollständig)';
    Heading.Align := alTop;
    FStatus := TLabel.Create(Self);
    FStatus.Name := 'ReadOnlyPartnershipStatus';
    FStatus.Parent := Self;
    FStatus.Font.Assign(Screen.MenuFont);
    FStatus.AutoSize := False;
    FStatus.WordWrap := True;
    FStatus.Height := LineHeight * 2 + 8;
    FStatus.Top := Heading.Top + Heading.Height;
    FStatus.Align := alTop;
    StringGrid3.Align := alClient;
    StringGrid3.Font.Assign(Screen.MenuFont);
    StringGrid3.TitleFont.Assign(Screen.MenuFont);
    StringGrid3.DefaultRowHeight := LineHeight * 3 div 2 + 4;
    StringGrid3.ColCount := 5;
    StringGrid3.RowCount := 2;
    StringGrid3.FixedRows := 1;
    StringGrid3.Cells[0, 0] := 'Nr.';
    StringGrid3.Cells[1, 0] := 'Partner';
    StringGrid3.Cells[2, 0] := 'Verbindung';
    StringGrid3.Cells[3, 0] := 'Kirchl. Heirat';
    StringGrid3.Cells[4, 0] := 'Partnerstatus';
    StringGrid3.ShowHint := False;
    StringGrid3.TabStop := True;
    StringGrid3.OnClick := nil;
    StringGrid3.OnMouseDown := @PartnerMouseDown;
    StringGrid3.OnDblClick := @PartnerDblClick;
    StringGrid3.OnKeyDown := @PartnerKeyDown;
    StringGrid3.Options := StringGrid3.Options - [goEditing];
  end;
  FLink.DataSource := nil;
  if FModule <> nil then FModule.RemoveFreeNotification(Self);
  FModule := AModule;
  if FModule <> nil then FModule.FreeNotification(Self);
  FLink.DataSource := ASource;
  UpdateReadOnlyPartnerships(Self);
end;

procedure TAHW52RelationshipsFrame.UpdateReadOnlyPartnerships(Sender: TObject);
var
  Status: TConfiguredPartnershipStatus;
  Rows: TConfiguredPartnerships;
  I: Integer;

  function PartnerState(AStatus: TConfiguredParentResult): string;
  begin
    case AStatus of
      cprFound: Result := 'verfügbar';
      cprFieldMissing: Result := 'Feld fehlt';
      cprNotEntered: Result := 'nicht eingetragen';
      cprInvalid: Result := 'ungültiger Verweis';
      cprNotFound: Result := 'nicht gefunden';
      cprAmbiguous: Result := 'mehrdeutig';
      else Result := 'nicht verfügbar';
    end;
  end;

begin
  if FStatus = nil then Exit;
  ClearRows;
  FStatus.Caption := 'Personenauswahl nicht verfügbar.';
  if (FModule = nil) or (FLink = nil) then Exit;
  try
    Status := FModule.GetConfiguredPartnerships(FLink.DataSource, Rows);
    case Status of
      cpsNoPerson: FStatus.Caption := 'Keine Person ausgewählt.';
      cpsInvalidPerson: FStatus.Caption := 'Ungültige Personennummer.';
      cpsAmbiguousPerson: FStatus.Caption := 'Personennummer nicht eindeutig verfügbar.';
      cpsInvalidTable: FStatus.Caption := 'Partnerschaftsfeld Nummer fehlt oder ist ungültig.';
      cpsAvailable:
        begin
          FStatus.Caption := 'Partnerschaften aus MRG.DB; nicht vollständig.';
          if Length(Rows) = 0 then
            FStatus.Caption := FStatus.Caption + ' Keine Partnerschaften ermittelt.';
          if Length(Rows) > 0 then StringGrid3.RowCount := Length(Rows) + 1;
          for I := 0 to High(Rows) do
          begin
            if Rows[I].PartnerNumber > 0 then
              StringGrid3.Cells[0, I + 1] := IntToStr(Rows[I].PartnerNumber);
            StringGrid3.Cells[1, I + 1] := Trim(Rows[I].Surname + ' ' + Rows[I].GivenNames);
            if Rows[I].KindAvailable then StringGrid3.Cells[2, I + 1] := Rows[I].Kind
            else StringGrid3.Cells[2, I + 1] := '(Feld fehlt)';
            if Rows[I].YearAvailable then StringGrid3.Cells[3, I + 1] := Rows[I].Year
            else StringGrid3.Cells[3, I + 1] := '(Feld fehlt)';
            StringGrid3.Cells[4, I + 1] := PartnerState(Rows[I].PartnerStatus);
          end;
          FRows := Rows;
        end;
    end;
  except
    ClearRows;
    FStatus.Caption := 'Partnerschaftsanzeige fehlgeschlagen.';
  end;
end;

procedure TAHW52RelationshipsFrame.SelectPartner(ARow: Integer);
var
  Number: LongInt;
  ResultCode: TConfiguredPersonNumberResult;
begin
  if FSelecting or (FStatus = nil) then Exit;
  if (FModule = nil) or (FLink = nil) or (FLink.DataSource = nil) then
  begin
    FStatus.Caption := 'Personenauswahl nicht verfügbar.';
    Exit;
  end;
  if (ARow < 1) or (ARow > Length(FRows)) then
  begin
    FStatus.Caption := 'Keine Partnerschaftszeile ausgewählt.';
    Exit;
  end;
  if (FRows[ARow - 1].PartnerStatus <> cprFound) or
    (FRows[ARow - 1].PartnerNumber <= 0) then
  begin
    FStatus.Caption := 'Partner nicht eindeutig verfügbar.';
    Exit;
  end;
  Number := FRows[ARow - 1].PartnerNumber;
  FSelecting := True;
  try
    try
      ResultCode := FModule.SelectConfiguredPersonNumber(FLink.DataSource, Number);
      case ResultCode of
        cpnNotFound: FStatus.Caption := 'Partnerperson nicht gefunden.';
        cpnAmbiguous: FStatus.Caption := 'Personennummer ist mehrfach vorhanden.';
        cpnUnavailable: FStatus.Caption := 'Personenauswahl nicht verfügbar.';
      end;
    except
      FStatus.Caption := 'Partnernavigation fehlgeschlagen.';
    end;
  finally
    FSelecting := False;
  end;
end;

procedure TAHW52RelationshipsFrame.PartnerMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
  Bounds: TRect;
begin
  FClickRow := -1;
  if (Sender <> StringGrid3) or (Button <> mbLeft) then Exit;
  StringGrid3.MouseToCell(X, Y, Col, Row);
  if (Col >= 0) and (Row >= 1) and (Row <= Length(FRows)) then
  begin
    Bounds := StringGrid3.CellRect(Col, Row);
    if PtInRect(Bounds, Point(X, Y)) then FClickRow := Row;
  end;
end;

procedure TAHW52RelationshipsFrame.PartnerDblClick(Sender: TObject);
var
  Row: Integer;
begin
  if (FLink = nil) or (Sender <> StringGrid3) then Exit;
  Row := FClickRow;
  FClickRow := -1;
  if Row = StringGrid3.Row then SelectPartner(Row);
end;

procedure TAHW52RelationshipsFrame.PartnerKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Sender = StringGrid3) and (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    SelectPartner(StringGrid3.Row);
  end;
end;

procedure TAHW52RelationshipsFrame.TabSheet4Enter(Sender: TObject);
begin
  if FLink <> nil then UpdateReadOnlyPartnerships(Self);
end;

procedure TAHW52RelationshipsFrame.TabSheet4Exit(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.TabSheet4Show(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.StringGrid3Click(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.DBEdit37Exit(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.DBEdit45Exit(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.DBEdit63Exit(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.DBComboBox1Exit(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.ComboBox20Exit(Sender: TObject);
begin
end;

procedure TAHW52RelationshipsFrame.ComboBox11Exit(Sender: TObject);
begin
end;

end.
