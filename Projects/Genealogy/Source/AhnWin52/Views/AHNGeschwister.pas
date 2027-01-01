unit AHNGeschwister;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, StdCtrls, Grids, DB, Menus, AHNDatenmodul,
  AHNPersonenBezeichnung;

type
  TSiblingDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TGeschwisterFrame = class(TFrame)
  private
    FLink: TSiblingDataLink;
    FModule: TDataModule2;
    FStatus: TLabel;
    FRows: TConfiguredSiblings;
    FClickRow: Integer;
    FSelecting: Boolean;
    FOnBruderHinzufuegen, FOnSchwesterHinzufuegen: TNotifyEvent;
    procedure UpdateReadOnlySiblings(Sender: TObject);
    procedure LayoutReadOnlySiblings;
    procedure ReadOnlySiblingsResize(Sender: TObject);
    procedure ClearRows;
    procedure SelectSibling(ARow: Integer);
    procedure SiblingMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SiblingKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TDataModule2);
    property OnBruderHinzufuegen: TNotifyEvent read FOnBruderHinzufuegen
      write FOnBruderHinzufuegen;
    property OnSchwesterHinzufuegen: TNotifyEvent read FOnSchwesterHinzufuegen
      write FOnSchwesterHinzufuegen;
  published
    lblWert26: TLabel;
    grdGeschwister: TStringGrid;
    pmnGeschwister: TPopupMenu;
    mniBruderHinzufuegen: TMenuItem;
    mniSchwesterHinzufuegen: TMenuItem;
    procedure TabSheet5Enter(Sender: TObject);
    procedure GeschwisterDoppelklick(Sender: TObject);
    procedure BruderHinzufuegenClick(Sender: TObject);
    procedure SchwesterHinzufuegenClick(Sender: TObject);
    procedure pmnGeschwisterPopup(Sender: TObject);
  end;

implementation

{$R *.lfm}
{$WARN 5024 OFF}

uses SysUtils, Types, LCLType;

procedure TSiblingDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TSiblingDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

destructor TGeschwisterFrame.Destroy;
begin
  if FModule <> nil then FModule.RemoveFreeNotification(Self);
  FreeAndNil(FLink);
  inherited Destroy;
end;

procedure TGeschwisterFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FModule) then
  begin
    FModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlySiblings(Self);
  end;
end;

procedure TGeschwisterFrame.ClearRows;
var
  Col, Row: Integer;
begin
  FRows := nil;
  FClickRow := -1;
  for Row := 1 to grdGeschwister.RowCount - 1 do
    for Col := 0 to grdGeschwister.ColCount - 1 do
      grdGeschwister.Cells[Col, Row] := '';
  grdGeschwister.RowCount := 2;
end;

procedure TGeschwisterFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TDataModule2);
var
  LineHeight: Integer;
begin
  if (ASource <> nil) and
     ((AModule = nil) or (ASource.DataSet = nil) or
      not ASource.DataSet.Active or ASource.AutoEdit or ASource.DataSet.CanModify) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FLink = nil then
  begin
    FLink := TSiblingDataLink.Create;
    FLink.ReadOnly := True;
    FLink.OnChange := @UpdateReadOnlySiblings;
    LineHeight := Abs(Screen.MenuFont.Height);
    if LineHeight < 12 then LineHeight := 16;
    lblWert26.Align := alTop;
    lblWert26.AutoSize := False;
    lblWert26.Height := LineHeight + 8;
    lblWert26.Font.Assign(Screen.MenuFont);
    lblWert26.Caption := 'Geschwister aus gemeinsamen Eltern (unvollständig)';
    FStatus := TLabel.Create(Self);
    FStatus.Name := 'ReadOnlySiblingStatus';
    FStatus.Parent := Self;
    FStatus.Font.Assign(Screen.MenuFont);
    FStatus.AutoSize := False;
    FStatus.WordWrap := True;
    FStatus.Height := LineHeight * 2 + 8;
    FStatus.Top := lblWert26.Top + lblWert26.Height;
    FStatus.Align := alTop;
    FStatus.Caption := '';
    grdGeschwister.Align := alClient;
    grdGeschwister.Font.Assign(Screen.MenuFont);
    grdGeschwister.TitleFont.Assign(Screen.MenuFont);
    grdGeschwister.DefaultRowHeight := LineHeight * 3 div 2 + 4;
    grdGeschwister.ColCount := 3;
    grdGeschwister.RowCount := 2;
    grdGeschwister.FixedRows := 1;
    grdGeschwister.Cells[0, 0] := 'Nr.';
    grdGeschwister.Cells[1, 0] := 'Name';
    grdGeschwister.Cells[2, 0] := 'Gemeinsame Eltern';
    grdGeschwister.ShowHint := False;
    grdGeschwister.TabStop := True;
    grdGeschwister.OnMouseDown := @SiblingMouseDown;
    grdGeschwister.OnDblClick := @GeschwisterDoppelklick;
    grdGeschwister.OnKeyDown := @SiblingKeyDown;
    grdGeschwister.Options := grdGeschwister.Options - [goEditing];
    OnResize := @ReadOnlySiblingsResize;
    LayoutReadOnlySiblings;
  end;
  FLink.OnChange := nil;
  try
    FLink.DataSource := nil;
    if FModule <> nil then FModule.RemoveFreeNotification(Self);
    FModule := AModule;
    if FModule <> nil then FModule.FreeNotification(Self);
    FLink.DataSource := ASource;
  finally
    FLink.OnChange := @UpdateReadOnlySiblings;
  end;
  UpdateReadOnlySiblings(Self);
end;

procedure TGeschwisterFrame.ReadOnlySiblingsResize(Sender: TObject);
begin
  LayoutReadOnlySiblings;
end;

procedure TGeschwisterFrame.LayoutReadOnlySiblings;
var
  LineHeight, GridWidth, NumberWidth, ParentsWidth: Integer;
begin
  if grdGeschwister = nil then Exit;
  LineHeight := Abs(Screen.MenuFont.Height);
  if LineHeight < 12 then LineHeight := 16;
  GridWidth := ClientWidth - 2;
  if GridWidth < 120 then GridWidth := 120;
  NumberWidth := LineHeight * 3;
  ParentsWidth := LineHeight * 12;
  grdGeschwister.ColWidths[0] := NumberWidth;
  grdGeschwister.ColWidths[1] := GridWidth - NumberWidth - ParentsWidth;
  if grdGeschwister.ColWidths[1] < LineHeight * 6 then
    grdGeschwister.ColWidths[1] := LineHeight * 6;
  grdGeschwister.ColWidths[2] := GridWidth - NumberWidth -
    grdGeschwister.ColWidths[1];
  if grdGeschwister.ColWidths[2] < LineHeight * 6 then
    grdGeschwister.ColWidths[2] := LineHeight * 6;
end;

procedure TGeschwisterFrame.UpdateReadOnlySiblings(Sender: TObject);
var
  FatherStatus, MotherStatus: TConfiguredParentResult;
  Status: TConfiguredSiblingStatus;
  Siblings: TConfiguredSiblings;
  AmbiguousRows: Boolean;
  I: Integer;
  Relation: string;
  Personenname, Geburtsjahr, Sterbejahr, Beruf, Ort: string;

  function ParentState(AStatus: TConfiguredParentResult): string;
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
    Status := FModule.GetConfiguredSiblings(FLink.DataSource, FatherStatus,
      MotherStatus, Siblings, AmbiguousRows);
    case Status of
      cssNoPerson: FStatus.Caption := 'Keine Person ausgewählt.';
      cssInvalidPerson: FStatus.Caption := 'Ungültige Personennummer.';
      cssAmbiguousPerson: FStatus.Caption := 'Personennummer nicht eindeutig verfügbar.';
      cssAvailable:
        begin
          FStatus.Caption := 'Vater: ' + ParentState(FatherStatus) +
            '; Mutter: ' + ParentState(MotherStatus) + '.';
          if AmbiguousRows then
            FStatus.Caption := FStatus.Caption + ' Mehrdeutige Personen ausgelassen.';
          if Length(Siblings) = 0 then
            FStatus.Caption := FStatus.Caption + ' Keine Geschwister ermittelt.';
          if Length(Siblings) > 0 then grdGeschwister.RowCount := Length(Siblings) + 1;
          for I := 0 to High(Siblings) do
          begin
            grdGeschwister.Cells[0, I + 1] := IntToStr(Siblings[I].Number);
            ErzeugePersonenKursbezeichnung(Siblings[I].Surname,
              Siblings[I].GivenNames, Siblings[I].Familienname,
              Siblings[I].BirthYear, Siblings[I].BaptismYear,
              Siblings[I].DeathYear, Siblings[I].BurialYear, Siblings[I].Beruf,
              Siblings[I].Lebensort, Siblings[I].Sterbeort,
              Siblings[I].Geburtsort, Personenname, Geburtsjahr, Sterbejahr,
              Beruf, Ort);
            grdGeschwister.Cells[1, I + 1] := Personenname +
              PersonenKursZusatz(Geburtsjahr, Sterbejahr, Beruf, Ort);
            if Siblings[I].SharedFather and Siblings[I].SharedMother then
              Relation := 'Vater und Mutter'
            else if Siblings[I].SharedFather then Relation := 'Vater'
            else Relation := 'Mutter';
            grdGeschwister.Cells[2, I + 1] := Relation;
          end;
          FRows := Siblings;
        end;
    end;
  except
    ClearRows;
    FStatus.Caption := 'Geschwisteranzeige fehlgeschlagen.';
  end;
end;

procedure TGeschwisterFrame.SelectSibling(ARow: Integer);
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
    FStatus.Caption := 'Keine Geschwisterzeile ausgewählt.';
    Exit;
  end;
  Number := FRows[ARow - 1].Number;
  FSelecting := True;
  try
    try
      ResultCode := FModule.SelectConfiguredPersonNumber(FLink.DataSource, Number);
      case ResultCode of
        cpnNotFound: FStatus.Caption := 'Geschwisterperson nicht gefunden.';
        cpnAmbiguous: FStatus.Caption := 'Personennummer ist mehrfach vorhanden.';
        cpnUnavailable: FStatus.Caption := 'Personenauswahl nicht verfügbar.';
      end;
    except
      FStatus.Caption := 'Geschwisternavigation fehlgeschlagen.';
    end;
  finally
    FSelecting := False;
  end;
end;

procedure TGeschwisterFrame.SiblingMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col, Row: Integer;
  Bounds: TRect;
begin
  FClickRow := -1;
  if (Sender <> grdGeschwister) or (Button <> mbLeft) then Exit;
  if Shift = [] then ;
  grdGeschwister.MouseToCell(X, Y, Col, Row);
  if (Col >= 0) and (Row >= 1) and (Row <= Length(FRows)) then
  begin
    Bounds := grdGeschwister.CellRect(Col, Row);
    if PtInRect(Bounds, Point(X, Y)) then FClickRow := Row;
  end;
end;

procedure TGeschwisterFrame.SiblingKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Sender = grdGeschwister) and (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    SelectSibling(grdGeschwister.Row);
  end;
end;

procedure TGeschwisterFrame.TabSheet5Enter(Sender: TObject);
begin
  if FLink <> nil then UpdateReadOnlySiblings(Self);
end;

procedure TGeschwisterFrame.GeschwisterDoppelklick(Sender: TObject);
var
  Row: Integer;
begin
  if (FLink = nil) or (Sender <> grdGeschwister) then Exit;
  Row := FClickRow;
  FClickRow := -1;
  if Row = grdGeschwister.Row then SelectSibling(Row);
end;

procedure TGeschwisterFrame.BruderHinzufuegenClick(Sender: TObject);
begin
  if Assigned(FOnBruderHinzufuegen) then FOnBruderHinzufuegen(Self);
end;

procedure TGeschwisterFrame.SchwesterHinzufuegenClick(Sender: TObject);
begin
  if Assigned(FOnSchwesterHinzufuegen) then FOnSchwesterHinzufuegen(Self);
end;

procedure TGeschwisterFrame.pmnGeschwisterPopup(Sender: TObject);
begin
  mniBruderHinzufuegen.Enabled := Assigned(FOnBruderHinzufuegen);
  mniSchwesterHinzufuegen.Enabled := Assigned(FOnSchwesterHinzufuegen);
end;

end.
