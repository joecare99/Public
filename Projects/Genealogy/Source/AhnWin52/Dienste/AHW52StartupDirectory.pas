unit AHW52StartupDirectory;

{$mode objfpc}{$H+}

interface

type
  TTenantDirectoryPicker = function(out ADirectory: string): Boolean;

function ResolveStartupDirectory(const AConfiguredDirectory: string;
  APicker: TTenantDirectoryPicker; out ADirectory: string): Boolean;

implementation

uses
  SysUtils;

function ResolveStartupDirectory(const AConfiguredDirectory: string;
  APicker: TTenantDirectoryPicker; out ADirectory: string): Boolean;
begin
  ADirectory := AConfiguredDirectory;
  if Trim(ADirectory) <> '' then Exit(True);
  ADirectory := '';
  Result := Assigned(APicker) and APicker(ADirectory);
  if not Result or (Trim(ADirectory) = '') then
  begin
    ADirectory := '';
    Result := False;
  end;
end;

end.
