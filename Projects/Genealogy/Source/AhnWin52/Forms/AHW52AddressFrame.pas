unit AHW52AddressFrame;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, DB,
  GenealogyDataModule;

type
  TAddressDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  end;

  TAHW52AddressFrame = class(TFrame)
  published
    Label78: TLabel;
    Panel2: TPanel;
    Label73: TLabel;
    Label74: TLabel;
    Label75: TLabel;
    Label76: TLabel;
    Label77: TLabel;
    Shape9: TShape;
    Label82: TLabel;
    Label83: TLabel;
    Label84: TLabel;
    Shape10: TShape;
    Shape11: TShape;
    Label86: TLabel;
    Label87: TLabel;
    Label85: TLabel;
    Label88: TLabel;
    Label89: TLabel;
    Label90: TLabel;
    Label91: TLabel;
    Label92: TLabel;
    Label93: TLabel;
    DBEdit64: TDBEdit;
    DBEdit65: TDBEdit;
    DBEdit66: TDBEdit;
    DBEdit68: TDBEdit;
    DBEdit1: TDBEdit;
    DBEdit11: TDBEdit;
    DBEdit15: TDBEdit;
      ComboBox26: TComboBox;
      procedure ComboBox26Exit(Sender: TObject);
  private
    FAddressLink: TAddressDataLink;
    FAddressModule: TGenealogyDataModule;
    FAddressView: TMemo;
    procedure UpdateReadOnlyAddress(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TGenealogyDataModule);
    procedure TabSheet8Enter(Sender: TObject);
  end;

implementation

{$R *.lfm}

uses
  ReadOnlyPersonAddress;

procedure TAddressDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TAddressDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

destructor TAHW52AddressFrame.Destroy;
begin
  if FAddressModule <> nil then FAddressModule.RemoveFreeNotification(Self);
  FreeAndNil(FAddressLink);
  inherited Destroy;
end;

procedure TAHW52AddressFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FAddressModule) then
  begin
    FAddressModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlyAddress(Self);
  end;
end;

procedure TAHW52AddressFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TGenealogyDataModule);
var
  I, LineHeight: Integer;
begin
  if (ASource <> nil) and
    ((AModule = nil) or not AModule.IsConfiguredPersonSelection(ASource)) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FAddressLink = nil then
  begin
    FAddressLink := TAddressDataLink.Create;
    FAddressLink.ReadOnly := True;
    FAddressLink.FOnChange := @UpdateReadOnlyAddress;
    for I := 0 to ControlCount - 1 do
    begin
      Controls[I].Enabled := False;
      Controls[I].Visible := False;
    end;
    LineHeight := Abs(Screen.MenuFont.Height);
    if LineHeight < 12 then LineHeight := 16;
    FAddressView := TMemo.Create(Self);
    FAddressView.Name := 'ReadOnlyPersonAddress';
    FAddressView.Parent := Self;
    FAddressView.Font.Assign(Screen.MenuFont);
    FAddressView.ReadOnly := True;
    FAddressView.ScrollBars := ssAutoVertical;
    FAddressView.Constraints.MaxWidth := LineHeight * 60;
    FAddressView.Constraints.MaxHeight := LineHeight * 25;
    FAddressView.Align := alClient;
    FAddressView.BorderSpacing.Around := 12;
  end;
  FAddressLink.DataSource := nil;
  if FAddressModule <> nil then FAddressModule.RemoveFreeNotification(Self);
  FAddressModule := AModule;
  if FAddressModule <> nil then FAddressModule.FreeNotification(Self);
  FAddressLink.DataSource := ASource;
  UpdateReadOnlyAddress(Self);
end;

procedure TAHW52AddressFrame.UpdateReadOnlyAddress(Sender: TObject);
begin
  if FAddressView = nil then Exit;
  FAddressView.Clear;
  try
    if (FAddressModule = nil) or (FAddressLink = nil) or
       not FAddressModule.IsConfiguredPersonSelection(FAddressLink.DataSource) then
    begin
      FAddressView.Text := 'Personenadresse nicht verfügbar.';
      Exit;
    end;
    if FAddressLink.DataSet.IsEmpty then
    begin
      FAddressView.Text := 'Keine Person ausgewählt.';
      Exit;
    end;
    FAddressView.Lines.Add('Personenadresse (nur Lesen)');
    FAddressView.Lines.Add('');
    AppendReadOnlyAddress(CaptureReadOnlyAddress(FAddressLink.DataSet),
      FAddressView.Lines);
  except
    FAddressView.Text := 'Personenadresse konnte nicht gelesen werden.';
  end;
end;

procedure TAHW52AddressFrame.ComboBox26Exit(Sender: TObject);
begin
end;

procedure TAHW52AddressFrame.TabSheet8Enter(Sender: TObject);
begin
end;

end.
