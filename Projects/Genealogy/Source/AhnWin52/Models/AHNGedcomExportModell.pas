unit AHNGedcomExportModell;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

function GedcomExportVornamen(const AVornamen: AnsiString;
  AVorfahren: Boolean): AnsiString;
function GedcomExportName(const AName: AnsiString): AnsiString;
function GedcomNamensSonderzeichen(const AName, AVorname, AZeichen: string;
  out AFeld: string; out AZeichenGefunden: Char;
  out APosition: Integer): Boolean;

implementation

uses SysUtils, AHNHelpers;

function GedcomExportVornamen(const AVornamen: AnsiString;
  AVorfahren: Boolean): AnsiString;
begin
  Result := Trim(AVornamen);
  if Pos('!', Result) > 0 then
    if AVorfahren then
      Delete(Result, Pos('!', Result), 1)
    else
      Delete(Result, Pos('!', AVornamen), 1);
  Result := GedcomVornamenNormalisieren(Result);
end;

function GedcomExportName(const AName: AnsiString): AnsiString;
begin
  { "/" ist in GEDCOM der Nachnamensbegrenzer und darf im Namen selbst
    nicht vorkommen; ein Leerzeichen erhaelt den Namen lesbar. Kommas im
    Nachnamen sind dagegen gueltiger Text und bleiben unveraendert. }
  Result := StringReplace(AName, '/', ' ', [rfReplaceAll]);
end;

function GedcomNamensSonderzeichen(const AName, AVorname, AZeichen: string;
  out AFeld: string; out AZeichenGefunden: Char;
  out APosition: Integer): Boolean;

  function Finde(const AWert, AFeldname: string): Boolean;
  var
    I: Integer;
  begin
    Result := False;
    for I := 1 to Length(AWert) do
      if Pos(AWert[I], AZeichen) > 0 then
      begin
        AFeld := AFeldname;
        AZeichenGefunden := AWert[I];
        APosition := I;
        Result := True;
        Exit;
      end;
  end;

begin
  Result := False;
  AFeld := '';
  AZeichenGefunden := #0;
  APosition := 0;
  if AZeichen = '' then Exit;
  if Finde(AName, 'Name') then
  begin
    Result := True;
    Exit;
  end;
  Result := Finde(AVorname, 'Vorname');
end;

end.
