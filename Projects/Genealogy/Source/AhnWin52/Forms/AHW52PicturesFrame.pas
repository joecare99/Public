unit AHW52PicturesFrame;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, DB,
  GenealogyDataModule, AHW52PictureGalleryContracts,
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

  TAHW52PicturesFrame = class(TFrame)
  published
    Image2: TImage;
    Image3: TImage;
    Image4: TImage;
    Image5: TImage;
    Image6: TImage;
    Image7: TImage;
    Image13: TImage;
    Image12: TImage;
    Image11: TImage;
    Image10: TImage;
    Image9: TImage;
    Image8: TImage;
    Image14: TImage;
    Image15: TImage;
    Image16: TImage;
    Image17: TImage;
    Image18: TImage;
    Image19: TImage;
    Image26: TImage;
    Image25: TImage;
    Image24: TImage;
    Image23: TImage;
    Image22: TImage;
    Image21: TImage;
    Image20: TImage;
    Label94: TLabel;
    Label95: TLabel;
    Label96: TLabel;
    Label97: TLabel;
    Label98: TLabel;
    Label72: TLabel;
    procedure ImageClick(Sender: TObject);
  private
    FReadOnlyStatus: TLabel;
    FPicturesLink: TAHW52PicturesDataLink;
    FPicturesModule: TGenealogyDataModule;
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
    procedure BindReadOnlySelection(ASource: TDataSource;
      AModule: TGenealogyDataModule);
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

destructor TAHW52PicturesFrame.Destroy;
begin
  if FPicturesModule <> nil then
    FPicturesModule.RemoveFreeNotification(Self);
  FreeAndNil(FPicturesLink);
  inherited Destroy;
end;

procedure TAHW52PicturesFrame.Notification(AComponent: TComponent;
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

procedure TAHW52PicturesFrame.SetPicturesViewModel(
  const AViewModel: IAHW52PicturesViewModel);
begin
  FPicturesViewModel := AViewModel;
  UpdatePersonPictures(Self);
end;

procedure TAHW52PicturesFrame.BindReadOnlySelection(ASource: TDataSource;
  AModule: TGenealogyDataModule);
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

function TAHW52PicturesFrame.PictureSlot(ANumber: Integer): TImage;
begin
  Result := FindComponent('Image' + IntToStr(ANumber)) as TImage;
end;

function TAHW52PicturesFrame.ReadOnlyStatus: TLabel;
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

procedure TAHW52PicturesFrame.ClearPictureSlots;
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

procedure TAHW52PicturesFrame.UpdatePersonPictures(Sender: TObject);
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

procedure TAHW52PicturesFrame.DisplayPersonPictures(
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

procedure TAHW52PicturesFrame.EnableReadOnlyPlaceholder;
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

procedure TAHW52PicturesFrame.ImageClick(Sender: TObject);
begin
end;

procedure TAHW52PicturesFrame.TabSheet9Show(Sender: TObject);
begin
  UpdatePersonPictures(Sender);
end;

procedure TAHW52PicturesFrame.TabSheet9Exit(Sender: TObject);
begin
  ClearPictureSlots;
end;

end.
