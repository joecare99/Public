unit AHW52PersonTextFrame;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, DB,
  GenealogyDataModule;

type
  TPersonTextDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TAHW52PersonTextFrame = class(TFrame)
  published
    Label21: TLabel;
    DBMemo1: TDBMemo;
    procedure DBMemo1Exit(Sender: TObject);
  private
    FOnSaveRequested: TNotifyEvent;
    FTextLink: TPersonTextDataLink;
    FTextModule: TGenealogyDataModule;
    FReadOnlyText: TMemo;
    FTextStatus: TLabel;
    procedure UpdateReadOnlyText(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TGenealogyDataModule);
    property OnSaveRequested: TNotifyEvent
      read FOnSaveRequested write FOnSaveRequested;
  end;

implementation

{$R *.lfm}

procedure TPersonTextDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TPersonTextDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

destructor TAHW52PersonTextFrame.Destroy;
begin
  if FTextModule <> nil then FTextModule.RemoveFreeNotification(Self);
  FreeAndNil(FTextLink);
  inherited Destroy;
end;

procedure TAHW52PersonTextFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FTextModule) then
  begin
    FTextModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlyText(Self);
  end;
end;

procedure TAHW52PersonTextFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TGenealogyDataModule);
var
  StatusPanel: TPanel;
  LineHeight: Integer;
begin
  if (ASource <> nil) and
    ((AModule = nil) or not AModule.IsConfiguredPersonSelection(ASource)) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FTextLink = nil then
  begin
    FTextLink := TPersonTextDataLink.Create;
    FTextLink.ReadOnly := True;
    FTextLink.OnChange := @UpdateReadOnlyText;
    DBMemo1.Enabled := False;
    DBMemo1.Visible := False;
    Label21.Enabled := False;
    Label21.Visible := False;
    LineHeight := Abs(Screen.MenuFont.Height);
    if LineHeight < 12 then LineHeight := 16;
    StatusPanel := TPanel.Create(Self);
    StatusPanel.Parent := Self;
    StatusPanel.Align := alTop;
    StatusPanel.BevelOuter := bvNone;
    StatusPanel.Height := LineHeight * 3;
    FTextStatus := TLabel.Create(Self);
    FTextStatus.Name := 'ReadOnlyPersonTextStatus';
    FTextStatus.Parent := StatusPanel;
    FTextStatus.Font.Assign(Screen.MenuFont);
    FTextStatus.AutoSize := False;
    FTextStatus.Align := alClient;
    FTextStatus.BorderSpacing.Left := LineHeight;
    FTextStatus.BorderSpacing.Top := LineHeight;
    FReadOnlyText := TMemo.Create(Self);
    FReadOnlyText.Name := 'ReadOnlyPersonText';
    FReadOnlyText.Parent := Self;
    FReadOnlyText.Font.Assign(Screen.MenuFont);
    FReadOnlyText.ReadOnly := True;
    FReadOnlyText.ScrollBars := ssAutoVertical;
    FReadOnlyText.Constraints.MaxWidth := LineHeight * 60;
    FReadOnlyText.Constraints.MaxHeight := LineHeight * 40;
    FReadOnlyText.Align := alClient;
    FReadOnlyText.BorderSpacing.Around := 12;
  end;
  FTextLink.DataSource := nil;
  if FTextModule <> nil then FTextModule.RemoveFreeNotification(Self);
  FTextModule := AModule;
  if FTextModule <> nil then FTextModule.FreeNotification(Self);
  FTextLink.DataSource := ASource;
  UpdateReadOnlyText(Self);
end;

procedure TAHW52PersonTextFrame.UpdateReadOnlyText(Sender: TObject);
var
  Field: TField;
  Value: string;
begin
  if (FReadOnlyText = nil) or (FTextStatus = nil) then Exit;
  FReadOnlyText.Clear;
  FTextStatus.Caption := 'Personentext nicht verfügbar.';
  try
    if (FTextModule = nil) or (FTextLink = nil) or
       not FTextModule.IsConfiguredPersonSelection(FTextLink.DataSource) then Exit;
    if FTextLink.DataSet.IsEmpty then
    begin
      FTextStatus.Caption := 'Keine Person ausgewählt.';
      Exit;
    end;
    Field := FTextLink.DataSet.FindField('Kommentar');
    if Field = nil then
    begin
      FTextStatus.Caption := 'Das Feld Kommentar ist nicht verfügbar.';
      Exit;
    end;
    if Field.DataType <> ftMemo then
    begin
      FTextStatus.Caption := 'Der Feldtyp von Kommentar wird nicht unterstützt.';
      Exit;
    end;
    if Field.IsNull then Value := '' else Value := Field.AsString;
    if Value = '' then
      FTextStatus.Caption := 'Kein Personentext eingetragen.'
    else
    begin
      FReadOnlyText.Text := Value;
      FTextStatus.Caption := 'Personentext (nur Lesen)';
    end;
  except
    FReadOnlyText.Clear;
    FTextStatus.Caption := 'Personentext konnte nicht gelesen werden.';
  end;
end;

procedure TAHW52PersonTextFrame.DBMemo1Exit(Sender: TObject);
begin
  if (FTextLink = nil) and Assigned(FOnSaveRequested) then
    FOnSaveRequested(Sender);
end;

end.
