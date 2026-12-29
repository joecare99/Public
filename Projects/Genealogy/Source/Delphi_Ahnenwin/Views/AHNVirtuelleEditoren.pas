unit AHNVirtuelleEditoren;

interface

uses Classes, Controls, StdCtrls, DB, DBCtrls, AHNTextHint;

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

  TPersonenTitelEdit = class(TTextHintDBEdit)
  private
    FLaden: Boolean;
    FDatenGeaendert: TNotifyEvent;
    procedure AktualisiereFeld(Sender: TObject);
    procedure DatenGeaendert(Sender: TObject);
  protected
    procedure Change; override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TPersonenUIDLabel = class(TLabel)
  private
    FDatenlink: TFieldDataLink;
    function GetDataSource: TDataSource;
    procedure SetDataSource(AQuelle: TDataSource);
    procedure DatenGeaendert(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property DataSource: TDataSource read GetDataSource write SetDataSource;
  end;

implementation

uses AHNVirtuelleFelder;

constructor TPersonenKommentarMemo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  TFieldDataLink(Perform(CM_GETDATALINK, 0, 0)).OnUpdateData := AktualisiereFeld;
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
  if Field <> nil then
    Field.AsString := KommentarMitText(Field.AsString, Lines.Text);
end;

constructor TPersonenTitelEdit.Create(AOwner: TComponent);
var
  Datenlink: TFieldDataLink;
begin
  inherited Create(AOwner);
  Datenlink := TFieldDataLink(Perform(CM_GETDATALINK, 0, 0));
  FDatenGeaendert := Datenlink.OnDataChange;
  Datenlink.OnDataChange := DatenGeaendert;
  Datenlink.OnUpdateData := AktualisiereFeld;
end;

procedure TPersonenTitelEdit.Change;
begin
  if not FLaden then inherited Change;
end;

procedure TPersonenTitelEdit.DatenGeaendert(Sender: TObject);
begin
  FLaden := True;
  try
    if Assigned(FDatenGeaendert) then FDatenGeaendert(Sender);
    if Field = nil then Text := ''
    else Text := TitelFuerBearbeitung(Field.AsString);
  finally
    FLaden := False;
  end;
end;

procedure TPersonenTitelEdit.AktualisiereFeld(Sender: TObject);
begin
  if Field <> nil then
    Field.AsString := TitelImKommentarSetzen(Field.AsString, Text);
end;

constructor TPersonenUIDLabel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDatenlink := TFieldDataLink.Create;
  FDatenlink.FieldName := 'Kommentar';
  FDatenlink.OnDataChange := DatenGeaendert;
  DatenGeaendert(nil);
end;

destructor TPersonenUIDLabel.Destroy;
begin
  FDatenlink.Free;
  inherited Destroy;
end;

function TPersonenUIDLabel.GetDataSource: TDataSource;
begin
  Result := FDatenlink.DataSource;
end;

procedure TPersonenUIDLabel.SetDataSource(AQuelle: TDataSource);
begin
  FDatenlink.DataSource := AQuelle;
  DatenGeaendert(nil);
end;

procedure TPersonenUIDLabel.DatenGeaendert(Sender: TObject);
var
  UID: string;
begin
  UID := '';
  if FDatenlink.Field <> nil then UID := PersonenUID(FDatenlink.Field.AsString);
  if UID = '' then
    Caption := 'UID: -'
  else
    Caption := 'UID: ' + UID;
  Hint := Caption;
end;

initialization
  RegisterClass(TPersonenKommentarMemo);
  RegisterClass(TPersonenTitelEdit);
  RegisterClass(TPersonenUIDLabel);

end.
