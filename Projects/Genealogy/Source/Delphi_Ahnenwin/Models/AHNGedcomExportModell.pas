unit AHNGedcomExportModell;

interface

function GedcomExportVornamen(const AVornamen: AnsiString;
  AVorfahren: Boolean): AnsiString;

implementation

uses SysUtils;

function GedcomExportVornamen(const AVornamen: AnsiString;
  AVorfahren: Boolean): AnsiString;
begin
  Result := Trim(AVornamen);
  if Pos('!', Result) > 0 then
    if AVorfahren then
      Delete(Result, Pos('!', Result), 1)
    else
      Delete(Result, Pos('!', AVornamen), 1);
end;

end.
