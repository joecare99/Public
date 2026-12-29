unit MainFormCloseBehavior;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

uses
  Classes, SysUtils;

type
  IMainFormCloseActions = interface
    ['{6FC860D9-70EF-40D1-B4AE-CC1F01E572A8}']
    procedure ActivateDataPage;
    procedure SaveCurrentPerson;
    function ConfirmApplicationExit: Boolean;
    procedure PostPendingPerson;
    procedure PostPendingMarriage;
    procedure CreateBackupWhenPersonExists;
    procedure CloseApplicationDataSets;
    procedure WriteCaptionConfiguration;
    procedure ClearCachedPasswords;
    procedure TerminateApplication;
    procedure CancelClose;
  end;

/// Executes the recovered close sequence without depending on the LCL.
function ExecuteMainFormClose(const Actions: IMainFormCloseActions): Boolean;

/// Writes the legacy 51-byte ShortString[50] window-caption configuration.
procedure WriteMainFormCaptionConfiguration(const FileName, Caption: string);

function MainFormUserConfigDirectory: string;
procedure WriteMainFormUserCaptionConfiguration(const ConfigDirectory,
  Caption: string);

implementation

type
  TLegacyCaption = string[50];

function ExecuteMainFormClose(const Actions: IMainFormCloseActions): Boolean;
begin
  if Actions = nil then
    raise EArgumentNilException.Create('Actions');

  Actions.ActivateDataPage;
  Actions.SaveCurrentPerson;

  if not Actions.ConfirmApplicationExit then
  begin
    Actions.CancelClose;
    Exit(False);
  end;

  Actions.PostPendingPerson;
  Actions.PostPendingMarriage;
  Actions.CreateBackupWhenPersonExists;
  Actions.CloseApplicationDataSets;
  Actions.WriteCaptionConfiguration;
  Actions.ClearCachedPasswords;
  Actions.TerminateApplication;
  Result := True;
end;

procedure WriteMainFormCaptionConfiguration(const FileName, Caption: string);
var
  CaptionRecord: TLegacyCaption;
  OutputStream: TFileStream;
begin
  if FileName = '' then
    raise EArgumentException.Create('FileName must not be empty.');

  CaptionRecord := '';
  FillChar(CaptionRecord, SizeOf(CaptionRecord), 0);
  CaptionRecord := Caption;
  OutputStream := TFileStream.Create(FileName, fmCreate);
  try
    OutputStream.WriteBuffer(CaptionRecord[0], SizeOf(CaptionRecord));
  finally
    OutputStream.Free;
  end;
end;

function MainFormUserConfigDirectory: string;
var
  ExecutableDirectory: string;
begin
  Result := GetAppConfigDir(False);
  if (Trim(Result) = '') or
    not SameFileName(ExcludeTrailingPathDelimiter(Result),
      ExcludeTrailingPathDelimiter(ExpandFileName(Result))) then
    raise EInOutError.Create('The user configuration directory is unavailable.');
  ExecutableDirectory := ExtractFilePath(ExpandFileName(ParamStr(0)));
  if SameFileName(ExcludeTrailingPathDelimiter(Result),
    ExcludeTrailingPathDelimiter(ExecutableDirectory)) then
    raise EInOutError.Create(
      'The user configuration directory must not be the executable directory.');
end;

procedure WriteMainFormUserCaptionConfiguration(const ConfigDirectory,
  Caption: string);
begin
  if Trim(ConfigDirectory) = '' then
    raise EArgumentException.Create('ConfigDirectory must not be empty.');
  if not DirectoryExists(ConfigDirectory) and
    not ForceDirectories(ConfigDirectory) then
    raise EInOutError.CreateFmt(
      'Could not create user configuration directory "%s".', [ConfigDirectory]);
  WriteMainFormCaptionConfiguration(
    IncludeTrailingPathDelimiter(ConfigDirectory) + 'par2.cfg', Caption);
end;

end.
