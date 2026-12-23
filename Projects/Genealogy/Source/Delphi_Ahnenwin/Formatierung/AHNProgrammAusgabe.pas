unit AHNProgrammAusgabe;

interface

function ProgrammHTMLKommentar: string;

implementation

uses AHNProgrammUIStrings;

function ProgrammHTMLKommentar: string;
begin
  Result := '<!--Converted from ' + ProgrammName + ' (2013) by ' +
    ProgrammAutor + '-->';
end;

end.
