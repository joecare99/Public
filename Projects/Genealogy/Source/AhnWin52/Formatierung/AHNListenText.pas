unit AHNListenText;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses Classes;

procedure SchreibeListenText(const ADateiname, ATitel: string; AEintraege: TStrings);
procedure SchreibeSuchergebnisText(const ADateiname: string; AZeilen: TStrings);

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

procedure SchreibeSuchergebnisText(const ADateiname: string; AZeilen: TStrings);
var
  F: TextFile;
  I: Integer;
begin
  AssignFile(F, ADateiname);
  Rewrite(F);
  if IOResult = 0 then
  begin
    if Assigned(AZeilen) then
      for I := 0 to AZeilen.Count - 1 do
        WriteLn(F, AZeilen[I]);
    CloseFile(F);
  end;
end;

end.
