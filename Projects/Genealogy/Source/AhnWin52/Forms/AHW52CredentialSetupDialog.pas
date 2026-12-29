unit AHW52CredentialSetupDialog;

{$mode objfpc}{$H+}
{$WARN 5024 OFF}

interface

uses
  Classes, Controls, Forms, StdCtrls, AHW52CredentialStore;

type
  TCredentialSetupDialog = class(TForm)
  private
    FStore: IAHW52CredentialStore;
    FPasswordEdit, FConfirmationEdit: TEdit;
    FSaveButton, FCancelButton: TButton;
    FStatusLabel: TLabel;
    FWorker: TThread;
    procedure SaveClick(Sender: TObject);
    procedure SaveFinished(Sender: TObject);
    procedure SetBusy(Busy: Boolean);
    procedure ClearInputs;
  protected
    procedure DoHide; override;
  public
    constructor CreateForStore(AOwner: TComponent;
      const Store: IAHW52CredentialStore);
    function CloseQuery: Boolean; override;
    property PasswordEdit: TEdit read FPasswordEdit;
    property ConfirmationEdit: TEdit read FConfirmationEdit;
    property SaveButton: TButton read FSaveButton;
  end;

function RunCredentialSetup: Boolean;

implementation

uses
  Dialogs, SysUtils;

type
  TPasswordSaveThread = class(TThread)
  private
    FStore: IAHW52CredentialStore;
    FPassword, FConfirmation: TBytes;
    FResult: TAHW52PasswordSetupResult;
    FErrorMessage: string;
  protected
    procedure Execute; override;
  public
    constructor Create(const Store: IAHW52CredentialStore;
      var Password, Confirmation: TBytes);
    destructor Destroy; override;
  end;

procedure WipeString(var Value: string);
begin
  if Value <> '' then
  begin
    UniqueString(Value);
    FillChar(Value[1], Length(Value), 0);
  end;
  Value := '';
end;

function PasswordBytes(const Value: string): TBytes;
begin
  Result := nil;
  SetLength(Result, Length(Value));
  if Length(Value) > 0 then
    Move(Value[1], Result[0], Length(Value));
end;

constructor TPasswordSaveThread.Create(const Store: IAHW52CredentialStore;
  var Password, Confirmation: TBytes);
begin
  inherited Create(True);
  FStore := Store;
  FPassword := Password;
  Password := nil;
  FConfirmation := Confirmation;
  Confirmation := nil;
  FreeOnTerminate := True;
end;

destructor TPasswordSaveThread.Destroy;
begin
  ClearCredentialBytes(FPassword);
  ClearCredentialBytes(FConfirmation);
  inherited Destroy;
end;

procedure TPasswordSaveThread.Execute;
begin
  if Terminated then
    Exit;
  try
    FResult := SaveConfirmedPassword(FStore, FPassword, FConfirmation);
  except
    on E: EAHW52CredentialStore do
      FErrorMessage := E.Message;
    on E: Exception do
      FErrorMessage := 'Das Kennwort konnte nicht gespeichert werden.';
  end;
end;

constructor TCredentialSetupDialog.CreateForStore(AOwner: TComponent;
  const Store: IAHW52CredentialStore);
var
  LabelControl: TLabel;
begin
  inherited CreateNew(AOwner, 0);
  FStore := Store;
  Caption := 'Paradox-Kennwort speichern';
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  ClientWidth := 460;
  ClientHeight := 235;

  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Self;
  LabelControl.SetBounds(16, 14, 428, 40);
  LabelControl.WordWrap := True;
  LabelControl.Caption :=
    'Das Kennwort wird im Schluesselbund dieses Benutzerkontos gespeichert ' +
    'und ersetzt dort das bisherige AhnWin52-Kennwort.';

  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Self;
  LabelControl.SetBounds(16, 62, 165, 20);
  LabelControl.Caption := 'Kennwort:';
  FPasswordEdit := TEdit.Create(Self);
  FPasswordEdit.Parent := Self;
  FPasswordEdit.SetBounds(185, 59, 259, 24);
  FPasswordEdit.PasswordChar := '*';
  LabelControl.FocusControl := FPasswordEdit;

  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Self;
  LabelControl.SetBounds(16, 98, 165, 20);
  LabelControl.Caption := 'Kennwort bestaetigen:';
  FConfirmationEdit := TEdit.Create(Self);
  FConfirmationEdit.Parent := Self;
  FConfirmationEdit.SetBounds(185, 95, 259, 24);
  FConfirmationEdit.PasswordChar := '*';
  LabelControl.FocusControl := FConfirmationEdit;

  FStatusLabel := TLabel.Create(Self);
  FStatusLabel.Parent := Self;
  FStatusLabel.SetBounds(16, 132, 428, 35);
  FStatusLabel.WordWrap := True;

  FSaveButton := TButton.Create(Self);
  FSaveButton.Parent := Self;
  FSaveButton.SetBounds(252, 183, 92, 28);
  FSaveButton.Caption := 'Speichern';
  FSaveButton.Default := True;
  FSaveButton.OnClick := @SaveClick;

  FCancelButton := TButton.Create(Self);
  FCancelButton.Parent := Self;
  FCancelButton.SetBounds(352, 183, 92, 28);
  FCancelButton.Caption := 'Abbrechen';
  FCancelButton.Cancel := True;
  FCancelButton.ModalResult := mrCancel;
  ActiveControl := FPasswordEdit;
end;

procedure TCredentialSetupDialog.SetBusy(Busy: Boolean);
begin
  FPasswordEdit.Enabled := not Busy;
  FConfirmationEdit.Enabled := not Busy;
  FSaveButton.Enabled := not Busy;
  FCancelButton.Enabled := not Busy;
  if Busy then
    FStatusLabel.Caption :=
      'Schluesselbund wird geoeffnet; gegebenenfalls dort entsperren.'
  else
    FStatusLabel.Caption := '';
end;

procedure TCredentialSetupDialog.ClearInputs;
begin
  FPasswordEdit.Clear;
  FConfirmationEdit.Clear;
end;

procedure TCredentialSetupDialog.DoHide;
begin
  ClearInputs;
  inherited DoHide;
end;

function TCredentialSetupDialog.CloseQuery: Boolean;
begin
  Result := (FWorker = nil) and inherited CloseQuery;
end;

procedure TCredentialSetupDialog.SaveClick(Sender: TObject);
var
  PasswordText, ConfirmationText: string;
  Password, Confirmation: TBytes;
  Worker: TPasswordSaveThread;
begin
  if FWorker <> nil then
    Exit;
  Password := nil;
  Confirmation := nil;
  try
    try
      PasswordText := FPasswordEdit.Text;
      ConfirmationText := FConfirmationEdit.Text;
      Password := PasswordBytes(PasswordText);
      Confirmation := PasswordBytes(ConfirmationText);
    finally
      WipeString(PasswordText);
      WipeString(ConfirmationText);
      ClearInputs;
    end;
    Worker := TPasswordSaveThread.Create(FStore, Password, Confirmation);
    Worker.OnTerminate := @SaveFinished;
    FWorker := Worker;
    SetBusy(True);
    try
      Worker.Start;
    except
      FWorker := nil;
      Worker.OnTerminate := nil;
      Worker.FreeOnTerminate := False;
      Worker.Free;
      SetBusy(False);
      raise;
    end;
  finally
    ClearCredentialBytes(Password);
    ClearCredentialBytes(Confirmation);
  end;
end;

procedure TCredentialSetupDialog.SaveFinished(Sender: TObject);
var
  Worker: TPasswordSaveThread;
begin
  Worker := TPasswordSaveThread(Sender);
  FWorker := nil;
  SetBusy(False);
  if Worker.FErrorMessage <> '' then
    MessageDlg(Worker.FErrorMessage, mtError, [mbOK], 0)
  else
    case Worker.FResult of
      psSaved:
        begin
          ModalResult := mrOK;
          Exit;
        end;
      psEmpty:
        MessageDlg('Das Kennwort darf nicht leer sein.', mtError, [mbOK], 0);
      psMismatch:
        MessageDlg('Die Kennwoerter stimmen nicht ueberein.', mtError, [mbOK], 0);
    end;
  FPasswordEdit.SetFocus;
end;

function RunCredentialSetup: Boolean;
var
  Store: IAHW52CredentialStore;
  Dialog: TCredentialSetupDialog;
begin
  Store := CreateAHW52CredentialStore;
  Dialog := TCredentialSetupDialog.CreateForStore(nil, Store);
  try
    Result := Dialog.ShowModal = mrOK;
  finally
    Dialog.Free;
    Store := nil;
  end;
end;

end.
