unit AHW52Profil;

{-------------------------------------------------------------------------------
  Optional startup profiling. If AHNWIN52_PROFILE names a log file, timestamped
  lines are appended. Without the variable nothing is written.
-------------------------------------------------------------------------------}

{$mode objfpc}{$H+}

interface

type
  TAHW52PumpMethod = procedure of object;

var
  AHW52PumpMethod: TAHW52PumpMethod;

procedure AHW52ProfilLog(const AText: string);
procedure AHW52ProfilMark(const AName: string; var LastTick: QWord);
procedure AHW52Pump;

implementation

uses
  SysUtils, Classes;

procedure AHW52ProfilLog(const AText: string);
var
  FileName: string;
  Stream: TFileStream;
  Data: RawByteString;
begin
  FileName := GetEnvironmentVariable('AHNWIN52_PROFILE');
  if FileName = '' then
    Exit;
  Data := RawByteString(FormatDateTime('hh:nn:ss.zzz', Now) + ' ' + AText +
    LineEnding);
  try
    if FileExists(FileName) then
      Stream := TFileStream.Create(FileName, fmOpenReadWrite or fmShareDenyNone)
    else
      Stream := TFileStream.Create(FileName, fmCreate or fmShareDenyNone);
    try
      Stream.Seek(0, soEnd);
      if Data <> '' then
        Stream.WriteBuffer(Data[1], Length(Data));
    finally
      Stream.Free;
    end;
  except
    { Profiling must never break startup. }
  end;
end;

procedure AHW52ProfilMark(const AName: string; var LastTick: QWord);
var
  Jetzt: QWord;
begin
  Jetzt := GetTickCount64;
  AHW52ProfilLog(Format('%s: %d ms', [AName, Jetzt - LastTick]));
  LastTick := Jetzt;
  AHW52Pump;
end;

procedure AHW52Pump;
begin
  if Assigned(AHW52PumpMethod) then
    AHW52PumpMethod();
end;

end.
