unit AHNPersonenReferenzEdit;

interface

uses Classes, Controls, DB, DBCtrls, Menus, AHNTextHint,
  AHNPersonenReferenzen;

type
  TPersonenReferenzAktion = (praAuswaehlen, praNeuanlegen, praSpringen);
  TPersonenReferenzAktionEvent = procedure(Sender: TObject;
    AAktion: TPersonenReferenzAktion; ANummer: Integer) of object;

  TPersonenReferenzEdit = class(TTextHintDBEdit)
  private
    FDataLink: TFieldDataLink;
    FPreviousDataChange: TNotifyEvent;
    FRawText, FOriginalHint: string;
    FOriginalShowHint, FLoading, FEditing: Boolean;
    FPopupMenu: TPopupMenu;
    FOnPersonenReferenzAktion: TPersonenReferenzAktionEvent;
    FPersonenReferenzAufloesen: TPersonenReferenzAufloesen;
    FAuswaehlenItem, FNeuanlegenItem, FSpringenItem,
      FEntfernenItem: TMenuItem;
    procedure SetPersonenReferenzAufloesen(
      AValue: TPersonenReferenzAufloesen);
    procedure DataChanged(Sender: TObject);
    procedure UpdateData(Sender: TObject);
    procedure SetDisplayText;
    procedure PopupOeffnen(Sender: TObject);
    procedure AktionAusfuehren(Sender: TObject);
    function NummerUnterCursor: Integer;
    function AendernErlaubt: Boolean;
  protected
    procedure Change; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure PersonHinzufuegen(ANummer: Integer; const AAnzeige: string);
  published
    property OnPersonenReferenzAktion: TPersonenReferenzAktionEvent
      read FOnPersonenReferenzAktion write FOnPersonenReferenzAktion;
    property PersonenReferenzAufloesen: TPersonenReferenzAufloesen
      read FPersonenReferenzAufloesen write SetPersonenReferenzAufloesen;
  end;

implementation

uses SysUtils;

constructor TPersonenReferenzEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDataLink := TFieldDataLink(Perform(CM_GETDATALINK, 0, 0));
  if FDataLink <> nil then
  begin
    FPreviousDataChange := FDataLink.OnDataChange;
    FDataLink.OnDataChange := DataChanged;
    FDataLink.OnUpdateData := UpdateData;
  end;
  FPopupMenu := TPopupMenu.Create(Self);
  FPopupMenu.OnPopup := PopupOeffnen;

  FAuswaehlenItem := TMenuItem.Create(FPopupMenu);
  FAuswaehlenItem.Caption := 'Person auswählen...';
  FAuswaehlenItem.Tag := Ord(praAuswaehlen);
  FAuswaehlenItem.OnClick := AktionAusfuehren;
  FPopupMenu.Items.Add(FAuswaehlenItem);

  FNeuanlegenItem := TMenuItem.Create(FPopupMenu);
  FNeuanlegenItem.Caption := 'Neue Person anlegen...';
  FNeuanlegenItem.Tag := Ord(praNeuanlegen);
  FNeuanlegenItem.OnClick := AktionAusfuehren;
  FPopupMenu.Items.Add(FNeuanlegenItem);

  FSpringenItem := TMenuItem.Create(FPopupMenu);
  FSpringenItem.Caption := 'Zu dieser Person springen';
  FSpringenItem.Tag := Ord(praSpringen);
  FSpringenItem.OnClick := AktionAusfuehren;
  FPopupMenu.Items.Add(FSpringenItem);

  FPopupMenu.Items.Add(TMenuItem.Create(FPopupMenu));
  FEntfernenItem := TMenuItem.Create(FPopupMenu);
  FEntfernenItem.Caption := 'Eintrag entfernen';
  FEntfernenItem.Tag := -1;
  FEntfernenItem.OnClick := AktionAusfuehren;
  FPopupMenu.Items.Add(FEntfernenItem);
  PopupMenu := FPopupMenu;
end;

procedure TPersonenReferenzEdit.Loaded;
begin
  inherited Loaded;
  FOriginalHint := Hint;
  FOriginalShowHint := ShowHint;
  DataChanged(Self);
end;

procedure TPersonenReferenzEdit.Change;
begin
  if FLoading then Exit;
  if FEditing then FRawText := Text;
  inherited Change;
end;

procedure TPersonenReferenzEdit.DoEnter;
begin
  inherited DoEnter;
  FEditing := True;
  FLoading := True;
  try
    Text := FRawText;
  finally
    FLoading := False;
  end;
end;

procedure TPersonenReferenzEdit.DoExit;
begin
  if FEditing then FRawText := Text;
  inherited DoExit;
  FEditing := False;
  if Field <> nil then FRawText := Field.AsString;
  SetDisplayText;
end;

procedure TPersonenReferenzEdit.DataChanged(Sender: TObject);
var
  WasLaden: Boolean;
begin
  WasLaden := FLoading;
  FLoading := True;
  try
    if Assigned(FPreviousDataChange) then FPreviousDataChange(Sender);
    if FEditing then Exit;
    if Field = nil then FRawText := ''
    else FRawText := Field.AsString;
    SetDisplayText;
  finally
    FLoading := WasLaden;
  end;
end;

procedure TPersonenReferenzEdit.UpdateData(Sender: TObject);
begin
  if Field = nil then Exit;
  if FEditing then FRawText := Text;
  Field.AsString := FRawText;
end;

procedure TPersonenReferenzEdit.SetDisplayText;
var
  Anzeige: string;
begin
  if FEditing then Exit;
  Anzeige := FormatierePersonenReferenzen(FRawText,
    FPersonenReferenzAufloesen);
  if FRawText = '' then
  begin
    Hint := FOriginalHint;
    ShowHint := FOriginalShowHint;
    Text := '';
  end
  else
  begin
    Hint := Anzeige;
    ShowHint := True;
    Text := Anzeige;
  end;
end;

procedure TPersonenReferenzEdit.SetPersonenReferenzAufloesen(
  AValue: TPersonenReferenzAufloesen);
begin
  if (TMethod(FPersonenReferenzAufloesen).Code = TMethod(AValue).Code) and
    (TMethod(FPersonenReferenzAufloesen).Data = TMethod(AValue).Data) then Exit;
  FPersonenReferenzAufloesen := AValue;
  if (Field <> nil) and not FEditing then
  begin
    FRawText := Field.AsString;
    FLoading := True;
    try
      SetDisplayText;
    finally
      FLoading := False;
    end;
  end;
end;

function TPersonenReferenzEdit.AendernErlaubt: Boolean;
begin
  Result := not ReadOnly and (DataSource <> nil) and
    (DataSource.DataSet <> nil) and DataSource.DataSet.Active and
    DataSource.DataSet.CanModify and (Field <> nil) and not Field.ReadOnly;
end;

function TPersonenReferenzEdit.NummerUnterCursor: Integer;
var
  Eintraege: TStringList;
  I, Anfang, Trenner, Ende, CaretPosition: Integer;
begin
  Result := 0;
  Eintraege := TStringList.Create;
  try
    ZerlegePersonenReferenzen(Text, Eintraege);
    CaretPosition := SelStart + 1;
    Anfang := 1;
    for I := 0 to Eintraege.Count - 1 do
    begin
      Trenner := Pos(';', Copy(Text, Anfang, MaxInt));
      if Trenner = 0 then
        Ende := Length(Text)
      else
        Ende := Anfang + Trenner - 2;
      if (CaretPosition >= Anfang) and (CaretPosition <= Ende + 1) then
      begin
        Result := PersonenReferenzNummer(Eintraege[I]);
        Exit;
      end;
      if Trenner = 0 then Break;
      Anfang := Ende + 2;
      while (Anfang <= Length(Text)) and (Text[Anfang] = ' ') do Inc(Anfang);
    end;
  finally
    Eintraege.Free;
  end;
end;

procedure TPersonenReferenzEdit.PopupOeffnen(Sender: TObject);
var
  Nummer: Integer;
begin
  if not Focused then
  begin
    SetFocus;
    SelStart := Length(Text);
  end;
  FAuswaehlenItem.Enabled := AendernErlaubt and
    Assigned(FOnPersonenReferenzAktion);
  FNeuanlegenItem.Enabled := AendernErlaubt and
    Assigned(FOnPersonenReferenzAktion);
  Nummer := NummerUnterCursor;
  FSpringenItem.Enabled := Nummer > 0;
  FEntfernenItem.Enabled := AendernErlaubt and (Trim(Text) <> '');
end;

procedure TPersonenReferenzEdit.AktionAusfuehren(Sender: TObject);
var
  Item: TMenuItem;
  Nummer: Integer;
  Aktion: TPersonenReferenzAktion;
begin
  if not (Sender is TMenuItem) then Exit;
  Item := TMenuItem(Sender);
  if Item = FEntfernenItem then
  begin
    if not AendernErlaubt then Exit;
    if DataSource.DataSet.State = dsBrowse then DataSource.DataSet.Edit;
    FRawText := EntfernePersonenreferenzBei(Text, SelStart);
    Text := FRawText;
    Exit;
  end;
  if not Assigned(FOnPersonenReferenzAktion) then Exit;
  Aktion := TPersonenReferenzAktion(Item.Tag);
  Nummer := 0;
  if Aktion = praSpringen then
  begin
    Nummer := NummerUnterCursor;
    if Nummer <= 0 then Exit;
  end
  else if not AendernErlaubt then
    Exit;
  FOnPersonenReferenzAktion(Self, Aktion, Nummer);
end;

procedure TPersonenReferenzEdit.PersonHinzufuegen(ANummer: Integer;
  const AAnzeige: string);
var
  Neu: string;
  Feld: TField;
begin
  if not AendernErlaubt then
    raise EDatabaseError.Create('Das Referenzfeld ist nicht bearbeitbar.');
  if not Focused then SetFocus;
  Feld := Field;
  Neu := FuegePersonenReferenzHinzu(FRawText, ANummer, AAnzeige);
  if Neu = FRawText then Exit;
  if (Feld.Size > 0) and (Length(Neu) > Feld.Size) and
    (Trim(AAnzeige) <> '') then
    Neu := FuegePersonenReferenzHinzu(FRawText, ANummer, '');
  if (Feld.Size > 0) and (Length(Neu) > Feld.Size) then
    raise EDatabaseError.CreateFmt(
      'Die Referenz passt nicht in das Feld (%d/%d Zeichen).',
      [Length(Neu), Feld.Size]);
  if DataSource.DataSet.State = dsBrowse then DataSource.DataSet.Edit;
  FRawText := Neu;
  Text := Neu;
end;

initialization
  RegisterClass(TPersonenReferenzEdit);

end.
