unit AHNAdresse;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, DB,
  AHNDatenmodul, AHNAdresseAktionen, AHNTextHint;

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
    dbeAnschrift1: TTextHintDBEdit;
    dbeAnschrift2: TTextHintDBEdit;
    dbePostleitzahl: TTextHintDBEdit;
    dbeAdresszusatz: TTextHintDBEdit;
    dbeTelefon: TTextHintDBEdit;
    dbeEmail: TTextHintDBEdit;
    dbeWebAdresse: TTextHintDBEdit;
    cmbAdressort: TDBComboBox;
    procedure cmbAdressortExit(Sender: TObject);
    procedure OrtsfeldBetreten(Sender: TObject);
  private
    FAktionen: IAdresseAktionen;
    FOrtsfeldBetreten: TNotifyEvent;
    FAddressLink: TAddressDataLink;
    FEditableLink: TAddressDataLink;
    FAddressModule: TDataModule2;
    FAddressView: TMemo;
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
      AModule: TDataModule2);
    procedure TabSheet8Enter(Sender: TObject);
  end;

implementation

{$R *.lfm}
{$WARN 5024 OFF}

uses
  ReadOnlyPersonAddress, AHNAdresseVM;
{$WARN 5024 OFF}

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
  end;
  panAdresse.Visible := True;
  panAdresse.Enabled := True;
  lblAdresseTitel.Visible := True;
  dbeAnschrift1.DataSource := dscAdresse;
  dbeAnschrift2.DataSource := dscAdresse;
  dbePostleitzahl.DataSource := dscAdresse;
  dbeAdresszusatz.DataSource := dscAdresse;
  dbeTelefon.DataSource := dscAdresse;
  dbeEmail.DataSource := dscAdresse;
  dbeWebAdresse.DataSource := dscAdresse;
  cmbAdressort.DataSource := dscAdresse;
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
  AModule: TDataModule2);
begin
  if (ASource <> nil) and
    ((AModule = nil) or not AModule.IsConfiguredPersonSelection(ASource)) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FAddressLink = nil then
  begin
    FAddressLink := TAddressDataLink.Create;
    FAddressLink.ReadOnly := True;
    FAddressLink.FOnChange := @UpdateReadOnlyAddress;
    FAddressView := TMemo.Create(Self);
    FAddressView.Name := 'ReadOnlyPersonAddress';
    FAddressView.Parent := Self;
    FAddressView.Font.Assign(Screen.MenuFont);
    FAddressView.ReadOnly := True;
    FAddressView.ScrollBars := ssAutoVertical;
    FAddressView.Align := alClient;
    FAddressView.BorderSpacing.Around := 12;
    FAddressView.Visible := False;
  end;
  if FEditableLink <> nil then FEditableLink.DataSource := nil;
  dscAdresse.DataSet := nil;
  panAdresse.Visible := True;
  panAdresse.Enabled := True;
  lblAdresseTitel.Visible := True;
  FAddressLink.FOnChange := nil;
  try
    FAddressLink.DataSource := nil;
    if FAddressModule <> nil then FAddressModule.RemoveFreeNotification(Self);
    FAddressModule := AModule;
    if FAddressModule <> nil then FAddressModule.FreeNotification(Self);
    FAddressLink.DataSource := ASource;
  finally
    FAddressLink.FOnChange := @UpdateReadOnlyAddress;
  end;
  UpdateEditableAddress(Self);
  dbeAnschrift1.ReadOnly := True;
  dbeAnschrift2.ReadOnly := True;
  dbePostleitzahl.ReadOnly := True;
  dbeAdresszusatz.ReadOnly := True;
  dbeTelefon.ReadOnly := True;
  dbeEmail.ReadOnly := True;
  dbeWebAdresse.ReadOnly := True;
  cmbAdressort.ReadOnly := True;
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
  if lblAdresseTitel = nil then Exit;
  dbeAnschrift1.DataSource := nil;
  dbeAnschrift2.DataSource := nil;
  dbePostleitzahl.DataSource := nil;
  dbeAdresszusatz.DataSource := nil;
  dbeTelefon.DataSource := nil;
  dbeEmail.DataSource := nil;
  dbeWebAdresse.DataSource := nil;
  cmbAdressort.DataSource := nil;
  if (FAddressLink <> nil) and (FAddressLink.DataSet <> nil) and
     ((FAddressLink.DataSet.FindField(dbeAnschrift1.DataField) <> nil) or
      (FAddressLink.DataSet.FindField(dbeAnschrift2.DataField) <> nil) or
      (FAddressLink.DataSet.FindField(dbePostleitzahl.DataField) <> nil) or
      (FAddressLink.DataSet.FindField(dbeAdresszusatz.DataField) <> nil) or
      (FAddressLink.DataSet.FindField(dbeTelefon.DataField) <> nil) or
      (FAddressLink.DataSet.FindField(dbeEmail.DataField) <> nil) or
      (FAddressLink.DataSet.FindField(dbeWebAdresse.DataField) <> nil) or
      (FAddressLink.DataSet.FindField(cmbAdressort.DataField) <> nil)) then
  begin
    if (FAddressLink.DataSource <> nil) and
       (dscAdresse.DataSet <> FAddressLink.DataSource.DataSet) then
      dscAdresse.DataSet := FAddressLink.DataSource.DataSet;
    if FAddressLink.DataSet.FindField(dbeAnschrift1.DataField) <> nil then
      dbeAnschrift1.DataSource := dscAdresse;
    if FAddressLink.DataSet.FindField(dbeAnschrift2.DataField) <> nil then
      dbeAnschrift2.DataSource := dscAdresse;
    if FAddressLink.DataSet.FindField(dbePostleitzahl.DataField) <> nil then
      dbePostleitzahl.DataSource := dscAdresse;
    if FAddressLink.DataSet.FindField(dbeAdresszusatz.DataField) <> nil then
      dbeAdresszusatz.DataSource := dscAdresse;
    if FAddressLink.DataSet.FindField(dbeTelefon.DataField) <> nil then
      dbeTelefon.DataSource := dscAdresse;
    if FAddressLink.DataSet.FindField(dbeEmail.DataField) <> nil then
      dbeEmail.DataSource := dscAdresse;
    if FAddressLink.DataSet.FindField(dbeWebAdresse.DataField) <> nil then
      dbeWebAdresse.DataSource := dscAdresse;
    if FAddressLink.DataSet.FindField(cmbAdressort.DataField) <> nil then
      cmbAdressort.DataSource := dscAdresse;
  end
  else if (FAddressLink <> nil) and (dscAdresse.DataSet <> nil) then
    dscAdresse.DataSet := nil;
  lblAdresseTitel.Caption := '';
  if FAddressView <> nil then FAddressView.Clear;
  try
    if (FAddressModule = nil) or (FAddressLink = nil) or
       not FAddressModule.IsConfiguredPersonSelection(FAddressLink.DataSource) then
    begin
      if FAddressView <> nil then
        FAddressView.Text := 'Personenadresse nicht verfügbar.';
      Exit;
    end;
    if FAddressLink.DataSet.IsEmpty then
    begin
      if FAddressView <> nil then
        FAddressView.Text := 'Keine Person ausgewählt.';
      Exit;
    end;
    lblAdresseTitel.Caption := TAdresseViewModel.Titel(Feldtext('Name'),
      Feldtext('Vornamen'));
    if FAddressView <> nil then
    begin
      FAddressView.Lines.Add(TAdresseViewModel.Titel(Feldtext('Name'),
        Feldtext('Vornamen')) + ' (nur Lesen)');
      FAddressView.Lines.Add('');
      AppendReadOnlyAddress(CaptureReadOnlyAddress(FAddressLink.DataSet),
        FAddressView.Lines);
    end;
  except
    lblAdresseTitel.Caption := '';
    if FAddressView <> nil then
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
