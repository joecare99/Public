unit ReportPdfFilePublisher;

{$IFDEF FPC}
{$MODE DELPHI}
{$H+}
{$ENDIF}

interface

uses
  Classes;

procedure PublishPdfStream(const AFileName: string; APdfStream: TStream);

implementation

uses
  SysUtils, ReportPdfContracts
  {$IFDEF MSWINDOWS}, Windows{$ENDIF}
  {$IFDEF UNIX}, BaseUnix{$ENDIF};

{$IFDEF MSWINDOWS}
const
  MoveFileWriteThroughFlag = $00000008;
{$ENDIF}

procedure PublishPdfStream(const AFileName: string; APdfStream: TStream);
var
  destination: string;
  temporaryFile: string;
  fileStream: TFileStream;
  fileId: TGUID;
begin
  if APdfStream = nil then
    raise EReportPdfArgumentError.Create('APdfStream must not be nil.');
  if Trim(AFileName) = '' then
    raise EReportPdfArgumentError.Create('AFileName must not be blank.');

  destination := ExpandFileName(AFileName);
  if CreateGUID(fileId) <> 0 then
    raise EReportPdfError.Create('Could not create a unique temporary name.');
  temporaryFile := destination + '.' + GUIDToString(fileId) + '.tmp';

  try
    fileStream := TFileStream.Create(temporaryFile, fmCreate);
    try
      APdfStream.Position := 0;
      fileStream.CopyFrom(APdfStream, 0);
    finally
      fileStream.Free;
    end;

    {$IFDEF MSWINDOWS}
    if not MoveFileEx(PChar(temporaryFile), PChar(destination),
      MOVEFILE_REPLACE_EXISTING or MoveFileWriteThroughFlag) then
      raise EReportPdfError.CreateFmt(
        'Could not publish PDF "%s": %s',
        [destination, SysErrorMessage(GetLastError)]);
    {$ELSE}
    {$IFDEF UNIX}
    if fpRename(PChar(temporaryFile), PChar(destination)) <> 0 then
      raise EReportPdfError.CreateFmt(
        'Could not publish PDF "%s": %s',
        [destination, SysErrorMessage(fpGetErrNo)]);
    {$ELSE}
    raise EReportPdfError.Create(
      'Atomic PDF publication is not supported on this platform.');
    {$ENDIF}
    {$ENDIF}
  finally
    if FileExists(temporaryFile) then
      SysUtils.DeleteFile(temporaryFile);
  end;
end;

end.
