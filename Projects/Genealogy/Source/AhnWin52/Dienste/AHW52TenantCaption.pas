unit AHW52TenantCaption;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  SysUtils;

const
  AHW52TenantCaptionFile = 'par.cfg';
  AHW52TenantCaptionMaxLength = 50;

function AHW52DefaultCaption: string;

{ Reads the legacy 51-byte ShortString[50] window caption from the tenant's
  par.cfg without modifying the file. Missing, short or invalid files yield
  the supplied default caption. }
function ReadTenantCaption(const TenantDirectory,
  DefaultCaption: string): string;

implementation

uses
  Classes, AHNProgrammUIStrings;

function AHW52DefaultCaption: string;
begin
  Result := ProgrammName;
end;

function ReadTenantCaption(const TenantDirectory,
  DefaultCaption: string): string;
var
  FileName: string;
  Stream: TFileStream;
  RecordBytes: array[0..AHW52TenantCaptionMaxLength] of Byte;
  LengthByte: Integer;
  Raw: RawByteString;
begin
  Result := DefaultCaption;
  if Trim(TenantDirectory) = '' then Exit;
  FileName := IncludeTrailingPathDelimiter(TenantDirectory) +
    AHW52TenantCaptionFile;
  if not FileExists(FileName) then Exit;
  try
    Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
    try
      if Stream.Size < SizeOf(RecordBytes) then Exit;
      RecordBytes[0] := 0;
      FillChar(RecordBytes, SizeOf(RecordBytes), 0);
      Stream.ReadBuffer(RecordBytes, SizeOf(RecordBytes));
    finally
      Stream.Free;
    end;
  except
    Exit;
  end;
  LengthByte := RecordBytes[0];
  if LengthByte > AHW52TenantCaptionMaxLength then Exit;
  Raw := '';
  SetLength(Raw, LengthByte);
  if LengthByte > 0 then
    Move(RecordBytes[1], Raw[1], LengthByte);
  SetCodePage(Raw, DefaultSystemCodePage, False);
  Result := string(UTF8Encode(Raw));
end;

end.
