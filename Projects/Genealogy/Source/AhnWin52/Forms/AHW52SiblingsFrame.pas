unit AHW52SiblingsFrame;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, StdCtrls, Grids, DB, GenealogyDataModule;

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

  TAHW52SiblingsFrame = class(TFrame)
  private
    FLink: TSiblingDataLink;
    FModule: TGenealogyDataModule;
    FStatus: TLabel;
    procedure UpdateReadOnlySiblings(Sender: TObject);
    procedure ClearRows;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TGenealogyDataModule);
  published
    Label26: TLabel;
    StringGrid4: TStringGrid;
    procedure TabSheet5Enter(Sender: TObject);
    procedure StringGrid4DblClick(Sender: TObject);
  end;

implementation

{$R *.lfm}

uses SysUtils;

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

destructor TAHW52SiblingsFrame.Destroy;
begin
  if FModule <> nil then FModule.RemoveFreeNotification(Self);
  FreeAndNil(FLink);
  inherited Destroy;
end;

procedure TAHW52SiblingsFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FModule) then
  begin
    FModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlySiblings(Self);
  end;
end;

procedure TAHW52SiblingsFrame.ClearRows;
var
  Col, Row: Integer;
begin
  for Row := 1 to StringGrid4.RowCount - 1 do
    for Col := 0 to StringGrid4.ColCount - 1 do
      StringGrid4.Cells[Col, Row] := '';
  StringGrid4.RowCount := 2;
end;

procedure TAHW52SiblingsFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TGenealogyDataModule);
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
    Label26.Align := alTop;
    Label26.AutoSize := False;
    Label26.Height := LineHeight + 8;
    Label26.Font.Assign(Screen.MenuFont);
    Label26.Caption := 'Geschwister aus gemeinsamen Eltern (unvollständig)';
    FStatus := TLabel.Create(Self);
    FStatus.Name := 'ReadOnlySiblingStatus';
    FStatus.Parent := Self;
    FStatus.Font.Assign(Screen.MenuFont);
    FStatus.AutoSize := False;
    FStatus.WordWrap := True;
    FStatus.Height := LineHeight * 2 + 8;
    FStatus.Top := Label26.Top + Label26.Height;
    FStatus.Align := alTop;
    FStatus.Caption := '';
    StringGrid4.Align := alClient;
    StringGrid4.Font.Assign(Screen.MenuFont);
    StringGrid4.TitleFont.Assign(Screen.MenuFont);
    StringGrid4.DefaultRowHeight := LineHeight * 3 div 2 + 4;
    StringGrid4.ColCount := 3;
    StringGrid4.RowCount := 2;
    StringGrid4.FixedRows := 1;
    StringGrid4.Cells[0, 0] := 'Nr.';
    StringGrid4.Cells[1, 0] := 'Name';
    StringGrid4.Cells[2, 0] := 'Gemeinsame Eltern';
    StringGrid4.ShowHint := False;
    StringGrid4.OnDblClick := nil;
    StringGrid4.Options := StringGrid4.Options - [goEditing];
  end;
  FLink.DataSource := nil;
  if FModule <> nil then FModule.RemoveFreeNotification(Self);
  FModule := AModule;
  if FModule <> nil then FModule.FreeNotification(Self);
  FLink.DataSource := ASource;
  UpdateReadOnlySiblings(Self);
end;

procedure TAHW52SiblingsFrame.UpdateReadOnlySiblings(Sender: TObject);
var
  FatherStatus, MotherStatus: TConfiguredParentResult;
  Status: TConfiguredSiblingStatus;
  Siblings: TConfiguredSiblings;
  AmbiguousRows: Boolean;
  I: Integer;
  Relation: string;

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
          if Length(Siblings) > 0 then StringGrid4.RowCount := Length(Siblings) + 1;
          for I := 0 to High(Siblings) do
          begin
            StringGrid4.Cells[0, I + 1] := IntToStr(Siblings[I].Number);
            StringGrid4.Cells[1, I + 1] :=
              Trim(Siblings[I].Surname + ' ' + Siblings[I].GivenNames);
            if Siblings[I].SharedFather and Siblings[I].SharedMother then
              Relation := 'Vater und Mutter'
            else if Siblings[I].SharedFather then Relation := 'Vater'
            else Relation := 'Mutter';
            StringGrid4.Cells[2, I + 1] := Relation;
          end;
        end;
    end;
  except
    ClearRows;
    FStatus.Caption := 'Geschwisteranzeige fehlgeschlagen.';
  end;
end;

procedure TAHW52SiblingsFrame.TabSheet5Enter(Sender: TObject);
begin
  if FLink <> nil then UpdateReadOnlySiblings(Self);
end;

procedure TAHW52SiblingsFrame.StringGrid4DblClick(Sender: TObject);
begin
end;

end.
