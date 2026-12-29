unit AHNOrtBearbeiten;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  Classes, SysUtils, DB, DBCtrls, StdCtrls, ExtCtrls, Buttons, Forms,
  Controls, Graphics, LCLIntf, LCLType, LMessages,
  GenealogyDataModuleAccess, AHW52BufDataset, AHW52OrtslisteViewModel,
  AHNFokoAbkuerzungen;

type
  TForm33 = class(TForm)
    dbeAbk: TDBEdit;
    dbeGde: TDBEdit;
    dbeLkr: TDBEdit;
    dbeBland: TDBEdit;
    dbeLand: TDBEdit;
    dbePfr: TDBEdit;
    lblAbk252rzung: TLabel;
    lblNeuerOrtsName: TLabel;
    lblGemeinde: TLabel;
    lblLandkreis: TLabel;
    lblBundesLand: TLabel;
    lblLandinternat: TLabel;
    lblPfarreiKirchspiel: TLabel;
    dbeLg: TDBEdit;
    dbeBg: TDBEdit;
    lblL228ngengrad: TLabel;
    lblBreitengrad: TLabel;
    lblRegBezirk: TLabel;
    dbeRegBez: TDBEdit;
    lblPLZ: TLabel;
    dbePLZ: TDBEdit;
    shpWert1: TShape;
    bbtFertig: TBitBtn;
    lblWert12: TLabel;
    shpWert2: TShape;
    shpWert3: TShape;
    panWert1: TPanel;
    radWert1: TRadioButton;
    radAlleVorkommen228ndern: TRadioButton;
    bbtAbbruch: TBitBtn;
    edtName: TEdit;
    lblGOV: TLabel;
    dbeGov: TDBEdit;
    shpWert4: TShape;
    lblTabellezuTerrbzwLandsHilfeda: TLabel;
    dbeMaid: TDBEdit;
    lblMaidenhead: TLabel;
    dscOrte: TDataSource;
    procedure FormActivate(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure bbtFertigClick(Sender: TObject);
    procedure bbtAbbruchClick(Sender: TObject);
  private
    FViewModel: IAHW52OrtslisteViewModel;
    FEditData: TAHW52BufDataset;
    FAlterOrt: string;
    FCanEdit: Boolean;
    FOnGespeichert: TNotifyEvent;
    FOnAbbruch: TNotifyEvent;
    procedure CreateEditDataset;
    procedure SetzeBearbeitbar(AEdit: Boolean);
    function SammleDetails: TAHW52OrtDetails;
  protected
    procedure FehlerMelden(const AText: string); virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetViewModel(const AViewModel: IAHW52OrtslisteViewModel);
    procedure SetzeOrt(const AOrt: string; const ADetails: TAHW52OrtDetails;
      ACanEdit: Boolean);
    property OnGespeichert: TNotifyEvent read FOnGespeichert write FOnGespeichert;
    property OnAbbruch: TNotifyEvent read FOnAbbruch write FOnAbbruch;
  end;

implementation

uses Dialogs;

{$R *.lfm}
{$WARN 5024 OFF}

constructor TForm33.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  CreateEditDataset;
end;

destructor TForm33.Destroy;
begin
  if dscOrte <> nil then dscOrte.DataSet := nil;
  FreeAndNil(FEditData);
  inherited Destroy;
end;

procedure TForm33.CreateEditDataset;
begin
  FEditData := TAHW52BufDataset.Create(Self);
  FEditData.FieldDefs.Add('Ort', ftString, 40);
  FEditData.FieldDefs.Add('PLZ', ftString, 10);
  FEditData.FieldDefs.Add('Land', ftString, 50);
  FEditData.FieldDefs.Add('RegBez', ftString, 50);
  FEditData.FieldDefs.Add('Gov', ftString, 30);
  FEditData.FieldDefs.Add('Bland', ftString, 50);
  FEditData.FieldDefs.Add('Gde', ftString, 50);
  FEditData.FieldDefs.Add('Pfr', ftString, 50);
  FEditData.FieldDefs.Add('Lkr', ftString, 50);
  FEditData.FieldDefs.Add('Abk', ftString, 30);
  FEditData.FieldDefs.Add('Lg', ftString, 30);
  FEditData.FieldDefs.Add('Bg', ftString, 30);
  FEditData.FieldDefs.Add('Maid', ftString, 10);
  FEditData.CreateDataSet;
  dscOrte.DataSet := FEditData;
end;

procedure TForm33.SetViewModel(const AViewModel: IAHW52OrtslisteViewModel);
begin
  FViewModel := AViewModel;
end;

procedure TForm33.SetzeBearbeitbar(AEdit: Boolean);
begin
  FCanEdit := AEdit;
  edtName.ReadOnly := not AEdit;
  dbeAbk.ReadOnly := not AEdit;
  dbeGde.ReadOnly := not AEdit;
  dbeLkr.ReadOnly := not AEdit;
  dbeBland.ReadOnly := not AEdit;
  dbeLand.ReadOnly := not AEdit;
  dbePfr.ReadOnly := not AEdit;
  dbeLg.ReadOnly := not AEdit;
  dbeBg.ReadOnly := not AEdit;
  dbeRegBez.ReadOnly := not AEdit;
  dbePLZ.ReadOnly := not AEdit;
  dbeGov.ReadOnly := not AEdit;
  dbeMaid.ReadOnly := not AEdit;
  radWert1.Enabled := AEdit;
  radAlleVorkommen228ndern.Enabled := AEdit;
  bbtFertig.Enabled := AEdit;
end;

procedure TForm33.SetzeOrt(const AOrt: string;
  const ADetails: TAHW52OrtDetails; ACanEdit: Boolean);
begin
  FAlterOrt := AOrt;
  lblWert12.Caption := 'Aktueller Orts-Name: ' + AOrt;
  edtName.Text := AOrt;
  if not FEditData.Active then FEditData.CreateDataSet;
  if FEditData.State in [dsEdit, dsInsert] then FEditData.Cancel;
  FEditData.First;
  while not FEditData.EOF do FEditData.Delete;
  FEditData.Append;
  FEditData.FieldByName('Ort').AsString := ADetails.Ort;
  FEditData.FieldByName('PLZ').AsString := ADetails.PLZ;
  FEditData.FieldByName('Land').AsString := ADetails.Land;
  FEditData.FieldByName('RegBez').AsString := ADetails.RegBez;
  FEditData.FieldByName('Gov').AsString := ADetails.Gov;
  FEditData.FieldByName('Bland').AsString := ADetails.Bland;
  FEditData.FieldByName('Gde').AsString := ADetails.Gde;
  FEditData.FieldByName('Pfr').AsString := ADetails.Pfr;
  FEditData.FieldByName('Lkr').AsString := ADetails.Lkr;
  FEditData.FieldByName('Abk').AsString := ADetails.Abk;
  FEditData.FieldByName('Lg').AsString := ADetails.Lg;
  FEditData.FieldByName('Bg').AsString := ADetails.Bg;
  FEditData.FieldByName('Maid').AsString := ADetails.Maid;
  FEditData.Post;
  SetzeBearbeitbar(ACanEdit);
end;

function TForm33.SammleDetails: TAHW52OrtDetails;
begin
  Result := Default(TAHW52OrtDetails);
  Result.Ort := edtName.Text;
  Result.PLZ := FEditData.FieldByName('PLZ').AsString;
  Result.Land := FEditData.FieldByName('Land').AsString;
  Result.RegBez := FEditData.FieldByName('RegBez').AsString;
  Result.Gov := FEditData.FieldByName('Gov').AsString;
  Result.Bland := FEditData.FieldByName('Bland').AsString;
  Result.Gde := FEditData.FieldByName('Gde').AsString;
  Result.Pfr := FEditData.FieldByName('Pfr').AsString;
  Result.Lkr := FEditData.FieldByName('Lkr').AsString;
  Result.Abk := FEditData.FieldByName('Abk').AsString;
  Result.Lg := FEditData.FieldByName('Lg').AsString;
  Result.Bg := FEditData.FieldByName('Bg').AsString;
  Result.Maid := FEditData.FieldByName('Maid').AsString;
end;

procedure TForm33.FehlerMelden(const AText: string);
begin
  MessageDlg(AText, mtError, [mbOK], 0);
end;

procedure TForm33.FormActivate(Sender: TObject);
begin
  if (edtName.Text = '') and (FAlterOrt <> '') then
    edtName.Text := FAlterOrt;
end;

procedure TForm33.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    PostMessage(Handle, LM_KEYDOWN, VK_RETURN, 0);
  end;
end;

procedure TForm33.bbtFertigClick(Sender: TObject);
var
  Details: TAHW52OrtDetails;
  NeuerName: string;
begin
  if not FCanEdit then Exit;
  if FViewModel = nil then
  begin
    FehlerMelden('Die Orts-Verwaltung ist nicht verfügbar.');
    Exit;
  end;
  try
    if FEditData.State in [dsEdit, dsInsert] then FEditData.Post;
    Details := SammleDetails;
    NeuerName := edtName.Text;
    FViewModel.SpeichereOrt(FAlterOrt, NeuerName, Details,
      radAlleVorkommen228ndern.Checked);
  except
    on E: Exception do
    begin
      FehlerMelden(E.Message);
      Exit;
    end;
  end;
  if Assigned(FOnGespeichert) then FOnGespeichert(Self);
  ModalResult := mrOk;
  Close;
end;

procedure TForm33.bbtAbbruchClick(Sender: TObject);
begin
  if Assigned(FOnAbbruch) then FOnAbbruch(Self);
  ModalResult := mrCancel;
  Close;
  if Form38 <> nil then Form38.Close;
end;

end.
