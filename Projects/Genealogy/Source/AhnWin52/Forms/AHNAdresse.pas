unit AHNAdresse;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, DB,
  GenealogyDataModule, AHNAdresseAktionen, AHW52FrameControlState;

type
  TAddressDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  end;

  TAdresseFrame = class(TFrame)
  published
    dscAdresse: TDataSource;
    lblAdresseTitel: TLabel;
    panAdresse: TPanel;
    lblAnschrift1: TLabel;
    lblAnschrift2: TLabel;
    lblPostleitzahl: TLabel;
    lblOrt: TLabel;
    lblAdresszusatz: TLabel;
    shpAdressrahmen: TShape;
    lblTelefon: TLabel;
    lblEmail: TLabel;
    lblWebAdresse: TLabel;
    shpKontaktTrennlinie: TShape;
    shpKontaktRahmen: TShape;
    lblBeispielEmail: TLabel;
    lblBeispielWebAdresse: TLabel;
    lblBeispielTelefon: TLabel;
    lblBeispielAnschrift1: TLabel;
    lblBeispielAnschrift2: TLabel;
    lblBeispielPostleitzahl: TLabel;
    lblBeispielOrt: TLabel;
    lblBeispielAdresszusatz: TLabel;
    lblBeispiele: TLabel;
    dbeAnschrift1: TDBEdit;
    dbeAnschrift2: TDBEdit;
    dbePostleitzahl: TDBEdit;
    dbeAdresszusatz: TDBEdit;
    dbeTelefon: TDBEdit;
    dbeEmail: TDBEdit;
    dbeWebAdresse: TDBEdit;
    cmbAdressort: TDBComboBox;
    procedure cmbAdressortExit(Sender: TObject);
    procedure OrtsfeldBetreten(Sender: TObject);
  private
    FAktionen: IAdresseAktionen;
    FOrtsfeldBetreten: TNotifyEvent;
    FAddressLink: TAddressDataLink;
    FEditableLink: TAddressDataLink;
    FAddressModule: TGenealogyDataModule;
    FAddressView: TMemo;
    FReadOnlyControlState: TFrameControlState;
    procedure UpdateReadOnlyAddress(Sender: TObject);
    procedure UpdateEditableAddress(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeAdresseAktionen(const AAktionen: IAdresseAktionen);
    procedure SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
    procedure ZeigeTitel(const AName, AVorname: string);
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TGenealogyDataModule);
    procedure TabSheet8Enter(Sender: TObject);
  end;

implementation

{$R *.lfm}

uses
  ReadOnlyPersonAddress, AHNAdresseVM;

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

destructor TAdresseFrame.Destroy;
begin
  if FAddressModule <> nil then FAddressModule.RemoveFreeNotification(Self);
  FreeAndNil(FEditableLink);
  FreeAndNil(FAddressLink);
  inherited Destroy;
end;

procedure TAdresseFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FAddressModule) then
  begin
    FAddressModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlyAddress(Self);
  end;
end;

procedure TAdresseFrame.BindeDaten(ADataSet: TDataSet);
begin
  if (FAddressLink <> nil) and (FAddressLink.DataSource <> nil) then
    raise EInvalidOperation.Create('Das Adressregister ist schreibgeschützt gebunden.');
  if FAddressLink <> nil then
  begin
    FreeAndNil(FAddressLink);
    if FAddressModule <> nil then FAddressModule.RemoveFreeNotification(Self);
    FAddressModule := nil;
    FreeAndNil(FAddressView);
    FReadOnlyControlState.Restore;
    FreeAndNil(FReadOnlyControlState);
  end;
  if FEditableLink = nil then
  begin
    FEditableLink := TAddressDataLink.Create;
    FEditableLink.FOnChange := @UpdateEditableAddress;
  end;
  FEditableLink.DataSource := dscAdresse;
  dscAdresse.DataSet := ADataSet;
  UpdateEditableAddress(Self);
end;

procedure TAdresseFrame.UpdateEditableAddress(Sender: TObject);
var
  Schreibgeschuetzt: Boolean;
begin
  Schreibgeschuetzt := (dscAdresse.DataSet = nil) or
    not dscAdresse.DataSet.Active or not dscAdresse.DataSet.CanModify;
  dbeAnschrift1.ReadOnly := Schreibgeschuetzt;
  dbeAnschrift2.ReadOnly := Schreibgeschuetzt;
  dbePostleitzahl.ReadOnly := Schreibgeschuetzt;
  dbeAdresszusatz.ReadOnly := Schreibgeschuetzt;
  dbeTelefon.ReadOnly := Schreibgeschuetzt;
  dbeEmail.ReadOnly := Schreibgeschuetzt;
  dbeWebAdresse.ReadOnly := Schreibgeschuetzt;
  cmbAdressort.ReadOnly := Schreibgeschuetzt;
end;

procedure TAdresseFrame.SetzeAdresseAktionen(const AAktionen: IAdresseAktionen);
begin
  FAktionen := AAktionen;
end;

procedure TAdresseFrame.SetzeOrtsfeldBetreten(ABetreten: TNotifyEvent);
begin
  FOrtsfeldBetreten := ABetreten;
end;

procedure TAdresseFrame.ZeigeTitel(const AName, AVorname: string);
begin
  lblAdresseTitel.Caption := TAdresseViewModel.Titel(AName, AVorname);
end;

procedure TAdresseFrame.OrtsfeldBetreten(Sender: TObject);
begin
  if (FAddressLink = nil) and Assigned(FOrtsfeldBetreten) then
    FOrtsfeldBetreten(Sender);
end;

procedure TAdresseFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TGenealogyDataModule);
var
  LineHeight: Integer;
begin
  if (ASource <> nil) and
    ((AModule = nil) or not AModule.IsConfiguredPersonSelection(ASource)) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FAddressLink = nil then
  begin
    FAddressLink := TAddressDataLink.Create;
    FAddressLink.ReadOnly := True;
    FAddressLink.FOnChange := @UpdateReadOnlyAddress;
    FReadOnlyControlState := TFrameControlState.Create(Self);
    FReadOnlyControlState.CaptureAndHide(Self, True);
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
  if FEditableLink <> nil then FEditableLink.DataSource := nil;
  dscAdresse.DataSet := nil;
  UpdateEditableAddress(Self);
  FAddressLink.DataSource := nil;
  if FAddressModule <> nil then FAddressModule.RemoveFreeNotification(Self);
  FAddressModule := AModule;
  if FAddressModule <> nil then FAddressModule.FreeNotification(Self);
  FAddressLink.DataSource := ASource;
  UpdateReadOnlyAddress(Self);
end;

procedure TAdresseFrame.UpdateReadOnlyAddress(Sender: TObject);

  function Feldtext(const AName: string): string;
  var
    Field: TField;
  begin
    Field := FAddressLink.DataSet.FindField(AName);
    if (Field = nil) or Field.IsNull then Result := ''
    else Result := Field.AsString;
  end;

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
    FAddressView.Lines.Add(TAdresseViewModel.Titel(Feldtext('Name'),
      Feldtext('Vornamen')) + ' (nur Lesen)');
    FAddressView.Lines.Add('');
    AppendReadOnlyAddress(CaptureReadOnlyAddress(FAddressLink.DataSet),
      FAddressView.Lines);
  except
    FAddressView.Text := 'Personenadresse konnte nicht gelesen werden.';
  end;
end;

procedure TAdresseFrame.cmbAdressortExit(Sender: TObject);
begin
  if (FAddressLink = nil) and Assigned(FAktionen) then
    FAktionen.AdressortVerlassen;
end;

procedure TAdresseFrame.TabSheet8Enter(Sender: TObject);
begin
end;

end.
