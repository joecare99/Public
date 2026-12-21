unit AHNListenText;

interface

uses Classes;

procedure SchreibeListenText(const ADateiname, ATitel: string; AEintraege: TStrings);

implementation

procedure SchreibeListenText(const ADateiname, ATitel: string; AEintraege: TStrings);
var
  F: TextFile;
  I: Integer;
begin
  AssignFile(F, ADateiname);
  Rewrite(F);
  if IOResult = 0 then
  begin
    WriteLn(F, ATitel);
    WriteLn(F, ' ');
    if Assigned(AEintraege) then
      for I := 0 to AEintraege.Count - 1 do
        WriteLn(F, AEintraege[I]);
    CloseFile(F);
  end;
end;

end.
