unit AHNOrtsliste;

{$mode objfpc}{$H+}
{$codepage utf8}
{$WARN 5024 OFF}

interface

uses
  Classes, SysUtils, Controls, Forms, StdCtrls, ExtCtrls, Buttons, Dialogs,
  GenealogyDataModuleAccess, AHW52OrtslisteContracts, AHW52OrtslisteViewModel,
  AHNListenText;

type
  TForm14 = class(TForm)
    bbtFertig: TBitBtn;
    shpTrennlinie: TShape;
    btnSuchen: TButton;
    chkGenau: TCheckBox;
    lstOrte: TListBox;
    btnSpeichern: TButton;
    procedure FormActivate(Sender: TObject);
    procedure lstOrteClick(Sender: TObject);
    procedure btnSpeichernClick(Sender: TObject);
    procedure lstOrteKeyPress(Sender: TObject; var Key: Char);
    procedure btnSuchenClick(Sender: TObject);
    procedure bbtFertigClick(Sender: TObject);
    procedure lstOrteDblClick(Sender: TObject);
  private
    FViewModel: IAHW52OrtslisteViewModel;
    FOnGespeichert: TNotifyEvent;
    FOnAbbruch: TNotifyEvent;
    procedure OrteChanged(Sender: TObject);
    procedure RefreshOrte;
    procedure SpeichereListe;
    procedure BearbeiteMarkiertenOrt;
  protected
    procedure OeffneOrtBearbeiten(const AOrt: string); virtual;
    function FrageSpeicherdatei(var ADateiname: string): Boolean; virtual;
    procedure ZeigeLeererEintragHinweis; virtual;
  public
    destructor Destroy; override;
    procedure SetViewModel(const AViewModel: IAHW52OrtslisteViewModel);
    property OnGespeichert: TNotifyEvent read FOnGespeichert write FOnGespeichert;
    property OnAbbruch: TNotifyEvent read FOnAbbruch write FOnAbbruch;
  end;

implementation

uses AHNOrtBearbeiten;

{$R *.lfm}
{$WARN 5024 OFF}

procedure TForm14.SetViewModel(const AViewModel: IAHW52OrtslisteViewModel);
begin
  if FViewModel <> nil then FViewModel.UnsubscribeChanged(@OrteChanged);
  FViewModel := AViewModel;
  if FViewModel <> nil then FViewModel.SubscribeChanged(@OrteChanged);
  RefreshOrte;
end;

destructor TForm14.Destroy;
begin
  if FViewModel <> nil then FViewModel.UnsubscribeChanged(@OrteChanged);
  inherited Destroy;
end;

procedure TForm14.OrteChanged(Sender: TObject);
begin
  RefreshOrte;
end;

procedure TForm14.RefreshOrte;
var
  Items: TAHW52OrtslisteItems;
  I: Integer;
  Vorher: string;
begin
  Vorher := '';
  if (lstOrte.ItemIndex >= 0) and (lstOrte.ItemIndex < lstOrte.Items.Count) then
    Vorher := lstOrte.Items[lstOrte.ItemIndex];
  lstOrte.Items.BeginUpdate;
  try
    lstOrte.Items.Clear;
    lstOrte.ItemIndex := -1;
    if FViewModel = nil then Exit;
    try
      if Vorher <> '' then FViewModel.SelectOrt(Vorher);
      FViewModel.Refresh;
      Items := FViewModel.Orte;
      for I := 0 to High(Items) do
        lstOrte.Items.Add(Items[I]);
      if FViewModel.SelectedOrt <> '' then
        lstOrte.ItemIndex := lstOrte.Items.IndexOf(FViewModel.SelectedOrt);
    except
      on E: Exception do
      begin
        lstOrte.Items.Clear;
        lstOrte.ItemIndex := -1;
      end;
    end;
  finally
    lstOrte.Items.EndUpdate;
  end;
end;

procedure TForm14.FormActivate(Sender: TObject);
begin
  if (FViewModel <> nil) and (lstOrte.ItemIndex >= 0) and
     (lstOrte.ItemIndex < lstOrte.Items.Count) then
    FViewModel.SelectOrt(lstOrte.Items[lstOrte.ItemIndex]);
  RefreshOrte;
  if FViewModel <> nil then
  begin
    if (FViewModel.SelectedOrt <> '') and
       (lstOrte.Items.IndexOf(FViewModel.SelectedOrt) >= 0) then
      lstOrte.ItemIndex := lstOrte.Items.IndexOf(FViewModel.SelectedOrt)
    else if lstOrte.Items.Count > 0 then
      lstOrte.ItemIndex := 0;
  end;
  lstOrte.SetFocus;
end;

procedure TForm14.lstOrteClick(Sender: TObject);
begin
  if FViewModel = nil then Exit;
  if (lstOrte.ItemIndex >= 0) and (lstOrte.ItemIndex < lstOrte.Items.Count) then
    FViewModel.SelectOrt(lstOrte.Items[lstOrte.ItemIndex])
  else
    FViewModel.SelectOrt('');
end;

procedure TForm14.ZeigeLeererEintragHinweis;
begin
  ShowMessage('Der leere Eintrag kann nicht geändert werden.');
end;

procedure TForm14.BearbeiteMarkiertenOrt;
var
  OrtText: string;
begin
  if FViewModel = nil then Exit;
  if (lstOrte.ItemIndex >= 0) and (lstOrte.ItemIndex < lstOrte.Items.Count) then
    OrtText := lstOrte.Items[lstOrte.ItemIndex]
  else
    OrtText := '';
  if Trim(OrtText) <> '' then
    FViewModel.SelectOrt(OrtText);
  if Trim(OrtText) = '' then
  begin
    ZeigeLeererEintragHinweis;
    Exit;
  end;
  OeffneOrtBearbeiten(OrtText);
end;

procedure TForm14.lstOrteDblClick(Sender: TObject);
begin
  BearbeiteMarkiertenOrt;
end;

procedure TForm14.lstOrteKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    BearbeiteMarkiertenOrt;
  end;
end;

procedure TForm14.OeffneOrtBearbeiten(const AOrt: string);
var
  Details: TAHW52OrtDetails;
  Form: TForm33;
  CanEdit: Boolean;
begin
  if FViewModel = nil then Exit;
  Details := Default(TAHW52OrtDetails);
  if not FViewModel.LeseOrtsdetails(AOrt, Details) then
  begin
    Details := Default(TAHW52OrtDetails);
    Details.Ort := AOrt;
  end;
  CanEdit := FViewModel.CanEdit;
  Form := TForm33.Create(Self);
  try
    Form.SetViewModel(FViewModel);
    Form.OnGespeichert := FOnGespeichert;
    Form.OnAbbruch := FOnAbbruch;
    Form.SetzeOrt(AOrt, Details, CanEdit);
    Form.ShowModal;
  finally
    Form.Free;
  end;
end;

function TForm14.FrageSpeicherdatei(var ADateiname: string): Boolean;
var
  Dialog: TSaveDialog;
begin
  Dialog := TSaveDialog.Create(nil);
  try
    Dialog.DefaultExt := 'txt';
    Dialog.Filter := 'Text-Dateien (*.txt)|*.txt';
    Dialog.Options := [ofHideReadOnly];
    Dialog.FileName := ADateiname;
    Result := Dialog.Execute;
    if Result then ADateiname := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

procedure TForm14.SpeichereListe;
var
  Dateiname: string;
begin
  Dateiname := 'Orte.txt';
  if not FrageSpeicherdatei(Dateiname) then Exit;
  SchreibeListenText(Dateiname, 'Orte', lstOrte.Items);
end;

procedure TForm14.btnSpeichernClick(Sender: TObject);
begin
  SpeichereListe;
end;

procedure TForm14.btnSuchenClick(Sender: TObject);
begin
  SpeichereListe;
end;

procedure TForm14.bbtFertigClick(Sender: TObject);
begin
  if FViewModel <> nil then FViewModel.SelectOrt('');
  lstOrte.ItemIndex := 0;
  ModalResult := mrCancel;
  Close;
end;

end.
