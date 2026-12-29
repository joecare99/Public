unit AHNBilderGalerie;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DB,
  AHNDatenmodul, AHW52PictureGalleryContracts,
  AHW52PicturesViewModel;

type
  TAHW52PicturesDataLink = class(TDataLink)
  private
    FOnChange: TNotifyEvent;
  protected
    procedure ActiveChanged; override;
    procedure RecordChanged(Field: TField); override;
  public
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  end;

  TBilderGalerieFrame = class(TFrame)
  published
    imgGalerie: TImage;
    imgWert3: TImage;
    imgWert4: TImage;
    imgWert5: TImage;
    imgWert6: TImage;
    imgWert7: TImage;
    imgWert13: TImage;
    imgWert12: TImage;
    imgWert11: TImage;
    imgWert10: TImage;
    imgWert9: TImage;
    imgWert8: TImage;
    imgWert14: TImage;
    imgWert15: TImage;
    imgWert16: TImage;
    imgWert17: TImage;
    imgWert18: TImage;
    imgWert19: TImage;
    imgWert26: TImage;
    imgWert25: TImage;
    imgWert24: TImage;
    imgWert23: TImage;
    imgWert22: TImage;
    imgWert21: TImage;
    imgWert20: TImage;
    lblWert94: TLabel;
    lblWert95: TLabel;
    lblWert96: TLabel;
    lblWert97: TLabel;
    lblWert98: TLabel;
    lblWert72: TLabel;
    procedure BildAngeklickt(Sender: TObject);
  private
    FReadOnlyStatus: TLabel;
    FPicturesLink: TAHW52PicturesDataLink;
    FPicturesModule: TDataModule2;
    FPicturesViewModel: IAHW52PicturesViewModel;
    procedure UpdatePersonPictures(Sender: TObject);
    procedure ClearPictureSlots;
    function PictureSlot(ANumber: Integer): TImage;
    function ReadOnlyStatus: TLabel;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    destructor Destroy; override;
    procedure SetPicturesViewModel(
      const AViewModel: IAHW52PicturesViewModel);
    procedure RefreshPersonPictures;
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TDataModule2);
    procedure DisplayPersonPictures(APersonNumber: LongInt;
      const ASurname, AGivenNames: string);
    procedure EnableReadOnlyPlaceholder;
    procedure TabSheet9Show(Sender: TObject);
    procedure TabSheet9Exit(Sender: TObject);
  end;

implementation

uses
  LazUTF8;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TAHW52PicturesDataLink.ActiveChanged;
begin
  inherited ActiveChanged;
  if Assigned(FOnChange) then FOnChange(Self);
end;

procedure TAHW52PicturesDataLink.RecordChanged(Field: TField);
begin
  inherited RecordChanged(Field);
  if Assigned(FOnChange) then FOnChange(Self);
end;

destructor TBilderGalerieFrame.Destroy;
begin
  if FPicturesModule <> nil then
    FPicturesModule.RemoveFreeNotification(Self);
  FreeAndNil(FPicturesLink);
  inherited Destroy;
end;

procedure TBilderGalerieFrame.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FPicturesModule) then
  begin
    FPicturesModule := nil;
    if FPicturesLink <> nil then FPicturesLink.DataSource := nil;
    if not (csDestroying in ComponentState) then UpdatePersonPictures(Self);
  end;
end;

procedure TBilderGalerieFrame.SetPicturesViewModel(
  const AViewModel: IAHW52PicturesViewModel);
begin
  FPicturesViewModel := AViewModel;
  UpdatePersonPictures(Self);
end;

procedure TBilderGalerieFrame.RefreshPersonPictures;
begin
  UpdatePersonPictures(Self);
end;

procedure TBilderGalerieFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TDataModule2);
begin
  if (ASource <> nil) and
    ((AModule = nil) or not AModule.IsConfiguredPersonSelection(ASource)) then
    raise EInvalidOperation.Create('Lesende Personenauswahl ist nicht verfügbar.');
  if FPicturesLink = nil then
  begin
    FPicturesLink := TAHW52PicturesDataLink.Create;
    FPicturesLink.ReadOnly := True;
    FPicturesLink.OnChange := @UpdatePersonPictures;
  end;
  FPicturesLink.DataSource := nil;
  if FPicturesModule <> nil then
    FPicturesModule.RemoveFreeNotification(Self);
  FPicturesModule := AModule;
  if FPicturesModule <> nil then
  begin
    FPicturesModule.FreeNotification(Self);
  end;
  FPicturesLink.DataSource := ASource;
  UpdatePersonPictures(Self);
end;

function TBilderGalerieFrame.PictureSlot(ANumber: Integer): TImage;
begin
  if ANumber = 2 then
    Result := imgGalerie
  else if (ANumber >= 3) and (ANumber <= 26) then
    Result := FindComponent('imgWert' + IntToStr(ANumber)) as TImage
  else
    Result := nil;
end;

function TBilderGalerieFrame.ReadOnlyStatus: TLabel;
var
  LineHeight: Integer;
begin
  if FReadOnlyStatus <> nil then Exit(FReadOnlyStatus);
  LineHeight := Abs(Screen.MenuFont.Height);
  if LineHeight < 12 then LineHeight := 16;
  FReadOnlyStatus := TLabel.Create(Self);
  FReadOnlyStatus.Name := 'ReadOnlyPicturesStatus';
  FReadOnlyStatus.Parent := Self;
  FReadOnlyStatus.Font.Assign(Screen.MenuFont);
  FReadOnlyStatus.AutoSize := True;
  FReadOnlyStatus.Left := LineHeight;
  FReadOnlyStatus.Top := 2;
  Result := FReadOnlyStatus;
end;

procedure TBilderGalerieFrame.ClearPictureSlots;
var
  Slot: Integer;
  Image: TImage;
begin
  for Slot := 2 to 26 do
  begin
    Image := PictureSlot(Slot);
    if Image = nil then Continue;
    Image.Picture.Clear;
    Image.Hint := '';
    Image.Visible := False;
    Image.Enabled := False;
  end;
end;

procedure TBilderGalerieFrame.UpdatePersonPictures(Sender: TObject);
var
  DataSet: TDataSet;
  NumberField, SurnameField, GivenNamesField: TField;
  PersonNumber: Integer;
  PersonCaption: string;
begin
  ClearPictureSlots;
  ReadOnlyStatus.Visible := True;
  ReadOnlyStatus.Caption := 'Bilder sind im Lesemodus noch nicht verfügbar.';
  if (FPicturesLink = nil) or (FPicturesLink.DataSource = nil) or
     (FPicturesModule = nil) or (FPicturesViewModel = nil) or
     not FPicturesModule.IsConfiguredPersonSelection(
       FPicturesLink.DataSource) then Exit;

  DataSet := FPicturesLink.DataSet;
  if (DataSet = nil) or not DataSet.Active or DataSet.IsEmpty then
  begin
    ReadOnlyStatus.Caption := 'Keine Person ausgewählt.';
    Exit;
  end;

  try
    NumberField := DataSet.FindField('Nummer');
    SurnameField := DataSet.FindField('Name');
    GivenNamesField := DataSet.FindField('Vornamen');
    if (NumberField = nil) or NumberField.IsNull then
    begin
      ReadOnlyStatus.Caption := 'Die Personennummer ist nicht verfügbar.';
      Exit;
    end;
    PersonNumber := NumberField.AsInteger;
    if (SurnameField <> nil) and not SurnameField.IsNull then
      PersonCaption := UTF8UpperCase(SurnameField.AsString);
    if (GivenNamesField <> nil) and not GivenNamesField.IsNull then
      PersonCaption := Trim(PersonCaption + ' ' + GivenNamesField.AsString);
    DisplayPersonPictures(PersonNumber, PersonCaption, '');
  except
    on E: Exception do
      ReadOnlyStatus.Caption := 'Bilder konnten nicht geladen werden: ' + E.Message;
  end;
end;

procedure TBilderGalerieFrame.DisplayPersonPictures(
  APersonNumber: LongInt; const ASurname, AGivenNames: string);
var
  Images: TAHW52PictureImages;
  Image: TImage;
  Stream: TMemoryStream;
  I, LoadedCount, ErrorCount: Integer;
  PersonCaption, StatusText: string;
begin
  ClearPictureSlots;
  if (FPicturesViewModel = nil) or (APersonNumber <= 0) then
  begin
    ReadOnlyStatus.Visible := True;
    ReadOnlyStatus.Caption := 'Bilder sind im Lesemodus noch nicht verfügbar.';
    Exit;
  end;
  PersonCaption := Trim(ASurname + ' ' + AGivenNames);
  LoadedCount := 0;
  ErrorCount := 0;
  Images := FPicturesViewModel.LoadPersonPictures(APersonNumber);
  for I := 0 to High(Images) do
  begin
    if (Images[I].Slot < 2) or (Images[I].Slot > 26) then
    begin
      Inc(ErrorCount);
      Continue;
    end;
    if Images[I].ErrorMessage <> '' then
    begin
      Inc(ErrorCount);
      Continue;
    end;
    Image := PictureSlot(Images[I].Slot);
    if Image = nil then
    begin
      Inc(ErrorCount);
      Continue;
    end;
    Stream := TMemoryStream.Create;
    try
      try
        if Length(Images[I].Content) = 0 then
          raise EInvalidOperation.Create('Die Bilddatei ist leer.');
        Stream.WriteBuffer(Images[I].Content[0], Length(Images[I].Content));
        Stream.Position := 0;
        Image.Picture.LoadFromStream(Stream);
        Image.Hint := Images[I].DisplayName;
        Image.Enabled := True;
        Image.Visible := True;
        Inc(LoadedCount);
      except
        on E: Exception do
        begin
          Image.Picture.Clear;
          Image.Visible := False;
          Image.Hint := '';
          Inc(ErrorCount);
        end;
      end;
    finally
      Stream.Free;
    end;
  end;

  if LoadedCount = 0 then
  begin
    if ErrorCount = 0 then
      StatusText := 'Keine Bilder für diese Person gefunden.'
    else
      StatusText := 'Die Bilder dieser Person konnten nicht geladen werden.';
  end
  else if ErrorCount > 0 then
    StatusText := 'Einige Bilder konnten nicht geladen werden.'
  else
    StatusText := '';
  if StatusText <> '' then
    ReadOnlyStatus.Caption := Trim(PersonCaption + ': ' + StatusText)
  else
    ReadOnlyStatus.Caption := PersonCaption;
  ReadOnlyStatus.Visible := (LoadedCount = 0) or (ErrorCount > 0) or
    (PersonCaption <> '');
end;

procedure TBilderGalerieFrame.EnableReadOnlyPlaceholder;
var
  I: Integer;
begin
  for I := 0 to ControlCount - 1 do
  begin
    if Controls[I] = FReadOnlyStatus then Continue;
    if Controls[I] is TImage then
      TImage(Controls[I]).Picture.Clear;
    Controls[I].Enabled := False;
    Controls[I].Visible := False;
  end;
  ReadOnlyStatus;
  FReadOnlyStatus.Caption := 'Bilder sind im Lesemodus noch nicht verfügbar.';
  FReadOnlyStatus.Enabled := True;
  FReadOnlyStatus.Visible := True;
end;

procedure TBilderGalerieFrame.BildAngeklickt(Sender: TObject);
begin
end;

procedure TBilderGalerieFrame.TabSheet9Show(Sender: TObject);
begin
  UpdatePersonPictures(Sender);
end;

procedure TBilderGalerieFrame.TabSheet9Exit(Sender: TObject);
begin
  ClearPictureSlots;
end;

end.
