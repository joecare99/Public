unit AHNProfil;

{-------------------------------------------------------------------------------
  Optional startup profiling. If the environment variable AHNWIN_PROFILE names
  a log file, AHNProfilLog appends timestamped lines and AHNProfilMark logs
  the milliseconds since the previous mark. Without the variable nothing is
  written.
-------------------------------------------------------------------------------}

interface

uses
  Windows;

procedure AHNProfilLog(const AText: string);
procedure AHNProfilMark(const AName: string; var LastTick: DWORD);

implementation

uses
  SysUtils, Classes;

procedure AHNProfilLog(const AText: string);
var
  FileName: string;
  Stream: TFileStream;
  Data: AnsiString;
begin
  FileName := GetEnvironmentVariable('AHNWIN_PROFILE');
  if FileName = '' then
    Exit;
  Data := AnsiString(FormatDateTime('hh:nn:ss.zzz', Now) + ' ' + AText +
    #13#10);
  try
    if FileExists(FileName) then
      Stream := TFileStream.Create(FileName, fmOpenReadWrite or fmShareDenyNone)
    else
      Stream := TFileStream.Create(FileName, fmCreate or fmShareDenyNone);
    try
      Stream.Seek(0, soEnd);
      Stream.WriteBuffer(Data[1], Length(Data));
    finally
      Stream.Free;
    end;
  except
    { Profiling must never break startup. }
  end;
end;

procedure AHNProfilMark(const AName: string; var LastTick: DWORD);
var
  Jetzt: DWORD;
begin
  {$IfDef FPC}
  Jetzt := DWORD(GetTickCount64);
  {$Else}
  Jetzt := GetTickCount;
  {$endIf}
  AHNProfilLog(Format('%s: %d ms', [AName, Jetzt - LastTick]));
  LastTick := Jetzt;
end;

end.
