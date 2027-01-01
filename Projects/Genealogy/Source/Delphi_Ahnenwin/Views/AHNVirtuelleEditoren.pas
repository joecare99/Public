unit AHNVirtuelleEditoren;

interface

uses Classes, Controls, StdCtrls, Graphics, ExtCtrls, DB, DBCtrls,
  AHNTextHint;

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

  TPersonenNamexEdit = class(TTextHintDBEdit)
  private
    FLoading: Boolean;
    FPreviousDataChange: TNotifyEvent;
    FStandardFarbe: TColor;
    FStandardHinweis: string;
    FStandardHinweisAnzeigen: Boolean;
    FWarnungsrahmen: TShape;
    procedure SetWarnungsrahmen(AWert: TShape);
    procedure DatenGeaendert(Sender: TObject);
    procedure AktualisiereFeld(Sender: TObject);
    procedure PruefeKapazitaet;
  protected
    procedure Change; override;
    procedure Loaded; override;
    function LeseWert(const ANamex: string): string; virtual; abstract;
    function SetzeWert(const ANamex, AWert: string): string; virtual; abstract;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Warnungsrahmen: TShape read FWarnungsrahmen
      write SetWarnungsrahmen;
  end;

  TPersonenAKAEdit = class(TPersonenNamexEdit)
  protected
    function LeseWert(const ANamex: string): string; override;
    function SetzeWert(const ANamex, AWert: string): string; override;
  end;

  TPersonenFamiliennameEdit = class(TPersonenNamexEdit)
  protected
    function LeseWert(const ANamex: string): string; override;
    function SetzeWert(const ANamex, AWert: string): string; override;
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

uses AHNVirtuelleFelder, AHNFamilienname;

resourcestring
  SNamexUeberlaenge = 'Name und Familienname ueberschreiten das Feldlimit. ' +
    'AKA werden beim Speichern zugunsten des Familiennamens gekuerzt.';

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

constructor TPersonenNamexEdit.Create(AOwner: TComponent);
var
  Datenlink: TFieldDataLink;
begin
  inherited Create(AOwner);
  FStandardFarbe := Color;
  FStandardHinweis := Hint;
  FStandardHinweisAnzeigen := ShowHint;
  Datenlink := TFieldDataLink(Perform(CM_GETDATALINK, 0, 0));
  if Datenlink <> nil then
  begin
    FPreviousDataChange := Datenlink.OnDataChange;
    Datenlink.OnDataChange := DatenGeaendert;
    Datenlink.OnUpdateData := AktualisiereFeld;
  end;
end;

procedure TPersonenNamexEdit.Loaded;
begin
  inherited Loaded;
  FStandardFarbe := Color;
  FStandardHinweis := Hint;
  FStandardHinweisAnzeigen := ShowHint;
  if FWarnungsrahmen <> nil then FWarnungsrahmen.Visible := False;
  PruefeKapazitaet;
end;

procedure TPersonenNamexEdit.SetWarnungsrahmen(AWert: TShape);
begin
  FWarnungsrahmen := AWert;
  if FWarnungsrahmen <> nil then
  begin
    FWarnungsrahmen.Visible := False;
    FWarnungsrahmen.Pen.Color := clRed;
    FWarnungsrahmen.Brush.Style := bsClear;
  end;
end;

procedure TPersonenNamexEdit.Change;
begin
  if not FLoading then inherited Change;
  PruefeKapazitaet;
end;

procedure TPersonenNamexEdit.DatenGeaendert(Sender: TObject);
var
  WarAmLaden: Boolean;
begin
  WarAmLaden := FLoading;
  FLoading := True;
  try
    if Assigned(FPreviousDataChange) then FPreviousDataChange(Sender);
    if Field = nil then
      Text := ''
    else
      Text := LeseWert(Field.AsString);
  finally
    FLoading := WarAmLaden;
  end;
  PruefeKapazitaet;
end;

procedure TPersonenNamexEdit.AktualisiereFeld(Sender: TObject);
var
  Namex: string;
  MaxLaenge: Integer;
begin
  if Field = nil then Exit;
  MaxLaenge := Field.Size;
  if MaxLaenge <= 0 then MaxLaenge := 60;
  Namex := SetzeWert(Field.AsString, Text);
  Namex := KuerzeNamex(Namex, MaxLaenge);
  FLoading := True;
  try
    Field.AsString := Namex;
    Text := LeseWert(Namex);
  finally
    FLoading := False;
  end;
  PruefeKapazitaet;
end;

procedure TPersonenNamexEdit.PruefeKapazitaet;
var
  MaxLaenge: Integer;
begin
  if (Field = nil) or (Field.Size <= 0) then
  begin
    Color := FStandardFarbe;
    Hint := FStandardHinweis;
    ShowHint := FStandardHinweisAnzeigen;
    if FWarnungsrahmen <> nil then FWarnungsrahmen.Visible := False;
    Exit;
  end;
  MaxLaenge := Length(SetzeWert(Field.AsString, Text));
  if MaxLaenge > Field.Size then
  begin
    Color := $00D6D6FF;
    Hint := SNamexUeberlaenge;
    ShowHint := True;
    if FWarnungsrahmen <> nil then FWarnungsrahmen.Visible := True;
  end
  else
  begin
    Color := FStandardFarbe;
    Hint := FStandardHinweis;
    ShowHint := FStandardHinweisAnzeigen;
    if FWarnungsrahmen <> nil then FWarnungsrahmen.Visible := False;
  end;
end;

function TPersonenAKAEdit.LeseWert(const ANamex: string): string;
var
  Teile: TNamexTeile;
begin
  ZerlegeNamex(ANamex, Teile);
  Result := Teile.Alias;
end;

function TPersonenAKAEdit.SetzeWert(const ANamex, AWert: string): string;
begin
  Result := SetzeNamexAlias(ANamex, AWert);
end;

function TPersonenFamiliennameEdit.LeseWert(const ANamex: string): string;
var
  Teile: TNamexTeile;
begin
  ZerlegeNamex(ANamex, Teile);
  Result := Teile.Familienname;
end;

function TPersonenFamiliennameEdit.SetzeWert(const ANamex,
  AWert: string): string;
begin
  Result := SetzeNamexFamilienname(ANamex, AWert);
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
  RegisterClass(TPersonenAKAEdit);
  RegisterClass(TPersonenFamiliennameEdit);
  RegisterClass(TPersonenUIDLabel);

end.
