unit AHNText;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls, DB,
  GenealogyDataModule, AHNTextAktionen, AHW52FrameControlState;

type
  TPersonenKommentarMemo = class(TDBMemo)
  private
    FLaden: Boolean;
    procedure AktualisiereFeld(Sender: TObject);
  protected
    procedure Change; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadMemo; override;
  end;

  TPersonTextDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TTextFrame = class(TFrame)
  published
    dscKommentar: TDataSource;
    lblTextTitel: TLabel;
    dbmKommentar: TPersonenKommentarMemo;
    procedure dbmKommentarExit(Sender: TObject);
  private
    FAktionen: ITextAktionen;
    FTextLink: TPersonTextDataLink;
    FEditableLink: TPersonTextDataLink;
    FTextModule: TGenealogyDataModule;
    FReadOnlyText: TMemo;
    FTextStatus: TLabel;
    FTextStatusPanel: TPanel;
    FReadOnlyControlState: TFrameControlState;
    procedure UpdateReadOnlyText(Sender: TObject);
    procedure UpdateEditableText(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure BindeDaten(ADataSet: TDataSet);
    procedure SetzeTextAktionen(const AAktionen: ITextAktionen);
    procedure ZeigeTitel(const AName, AVorname, AGebjahr, ATaufjahr,
      AStjahr, ABegjahr: AnsiString);
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TGenealogyDataModule);
  end;

implementation

uses
  AHNVirtuelleFelder, AHNTextVM;

{$R *.lfm}

constructor TPersonenKommentarMemo.Create(AOwner: TComponent);
var
  Link: TFieldDataLink;
begin
  inherited Create(AOwner);
  Link := TFieldDataLink(Pointer(Perform(CM_GETDATALINK, 0, 0)));
  Link.OnUpdateData := @AktualisiereFeld;
end;

procedure TPersonenKommentarMemo.Change;
begin
  if not FLaden then inherited Change;
end;

procedure TPersonenKommentarMemo.LoadMemo;
var
  Virtuell, Sichtbar: string;
begin
  FLaden := True;
  try
    inherited LoadMemo;
    if (Field <> nil) and Field.IsBlob then
    begin
      TrenneKommentar(Field.AsString, Virtuell, Sichtbar);
      Lines.Text := Sichtbar;
    end;
  finally
    FLaden := False;
  end;
end;

procedure TPersonenKommentarMemo.AktualisiereFeld(Sender: TObject);
begin
  if (Field <> nil) and Field.IsBlob then
    Field.AsString := KommentarMitText(Field.AsString, Lines.Text)
  else
    inherited UpdateData(Sender);
end;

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

destructor TTextFrame.Destroy;
begin
  if FTextModule <> nil then FTextModule.RemoveFreeNotification(Self);
  FreeAndNil(FEditableLink);
  FreeAndNil(FTextLink);
  inherited Destroy;
end;

procedure TTextFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FTextModule) then
  begin
    FTextModule := nil;
    if not (csDestroying in ComponentState) then UpdateReadOnlyText(Self);
  end;
end;

procedure TTextFrame.BindeDaten(ADataSet: TDataSet);
begin
  if (FTextLink <> nil) and (FTextLink.DataSource <> nil) then
    raise EInvalidOperation.Create('Das Textregister ist schreibgeschützt gebunden.');
  if FTextLink <> nil then
  begin
    FreeAndNil(FTextLink);
    if FTextModule <> nil then FTextModule.RemoveFreeNotification(Self);
    FTextModule := nil;
    FreeAndNil(FTextStatus);
    FreeAndNil(FTextStatusPanel);
    FreeAndNil(FReadOnlyText);
    FReadOnlyControlState.Restore;
    FreeAndNil(FReadOnlyControlState);
  end;
  if FEditableLink = nil then
  begin
    FEditableLink := TPersonTextDataLink.Create;
    FEditableLink.OnChange := @UpdateEditableText;
  end;
  FEditableLink.DataSource := dscKommentar;
  dscKommentar.DataSet := ADataSet;
  UpdateEditableText(Self);
end;

procedure TTextFrame.UpdateEditableText(Sender: TObject);
begin
  dbmKommentar.ReadOnly := (dscKommentar.DataSet = nil) or
    not dscKommentar.DataSet.Active or not dscKommentar.DataSet.CanModify;
end;

procedure TTextFrame.SetzeTextAktionen(const AAktionen: ITextAktionen);
begin
  FAktionen := AAktionen;
end;

procedure TTextFrame.ZeigeTitel(const AName, AVorname, AGebjahr, ATaufjahr,
  AStjahr, ABegjahr: AnsiString);
begin
  lblTextTitel.Caption := TTextViewModel.Titel(AName, AVorname, AGebjahr,
    ATaufjahr, AStjahr, ABegjahr);
end;

procedure TTextFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TGenealogyDataModule);
var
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
    FReadOnlyControlState := TFrameControlState.Create(Self);
    FReadOnlyControlState.CaptureAndHide(Self, True);
    LineHeight := Abs(Screen.MenuFont.Height);
    if LineHeight < 12 then LineHeight := 16;
    FTextStatusPanel := TPanel.Create(Self);
    FTextStatusPanel.Parent := Self;
    FTextStatusPanel.Align := alTop;
    FTextStatusPanel.BevelOuter := bvNone;
    FTextStatusPanel.Height := LineHeight * 3;
    FTextStatus := TLabel.Create(Self);
    FTextStatus.Name := 'ReadOnlyPersonTextStatus';
    FTextStatus.Parent := FTextStatusPanel;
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
  if FEditableLink <> nil then FEditableLink.DataSource := nil;
  dscKommentar.DataSet := nil;
  UpdateEditableText(Self);
  FTextLink.DataSource := nil;
  if FTextModule <> nil then FTextModule.RemoveFreeNotification(Self);
  FTextModule := AModule;
  if FTextModule <> nil then FTextModule.FreeNotification(Self);
  FTextLink.DataSource := ASource;
  UpdateReadOnlyText(Self);
end;

procedure TTextFrame.UpdateReadOnlyText(Sender: TObject);
var
  Field: TField;
  Value: string;

  function Feldtext(const AName: string): string;
  var
    AField: TField;
  begin
    AField := FTextLink.DataSet.FindField(AName);
    if (AField = nil) or AField.IsNull then Result := ''
    else Result := AField.AsString;
  end;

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
    if Field.IsNull then Value := ''
    else Value := SichtbarerKommentar(Field.AsString);
    if Value = '' then
      FTextStatus.Caption := 'Kein Personentext eingetragen.'
    else
    begin
      FReadOnlyText.Text := Value;
      FTextStatus.Caption := TTextViewModel.Titel(Feldtext('Name'),
        Feldtext('Vornamen'), Feldtext('Gebjahr'), Feldtext('Taufjahr'),
        Feldtext('Stjahr'), Feldtext('Begjahr')) + ' (nur Lesen)';
    end;
  except
    FReadOnlyText.Clear;
    FTextStatus.Caption := 'Personentext konnte nicht gelesen werden.';
  end;
end;

procedure TTextFrame.dbmKommentarExit(Sender: TObject);
begin
  if (FTextLink = nil) and Assigned(FAktionen) then
    FAktionen.KommentarVerlassen;
end;

initialization
  RegisterClass(TPersonenKommentarMemo);

end.
