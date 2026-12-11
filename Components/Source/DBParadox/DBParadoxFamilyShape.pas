unit DBParadoxFamilyShape;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

type
  TDBParadoxFamilyExtensions = array of string;
  EDBParadoxFamilyShapeError = class(Exception);

function CanonicalDBParadoxFamily(
  const Extensions: TDBParadoxFamilyExtensions): TDBParadoxFamilyExtensions;

implementation

function XGIndex(const Extension: string; Prefix: Char): Integer;
begin
  Result := -1;
  if (Length(Extension) <> 4) or (Extension[1] <> '.') or
    (UpCase(Extension[2]) <> Prefix) or (UpCase(Extension[3]) <> 'G') or
    (Extension[4] < '0') or (Extension[4] > '7') then
    Exit;
  Result := Ord(Extension[4]) - Ord('0');
end;

function CanonicalDBParadoxFamily(
  const Extensions: TDBParadoxFamilyExtensions): TDBParadoxFamilyExtensions;
var
  SeenX, SeenY: array[0..7] of Boolean;
  HasDB, HasPX, HasMB, HasClassicX, HasClassicY: Boolean;
  XCount, Index: SizeInt;
  Ext: string;
  N: Integer;
begin
  FillChar(SeenX, SizeOf(SeenX), 0);
  FillChar(SeenY, SizeOf(SeenY), 0);
  HasDB := False; HasPX := False; HasMB := False;
  HasClassicX := False; HasClassicY := False; XCount := 0;
  for Index := 0 to High(Extensions) do
  begin
    Ext := UpperCase(Extensions[Index]);
    if Ext = '.DB' then
    begin
      if HasDB then raise EDBParadoxFamilyShapeError.Create('Duplicate .DB member.');
      HasDB := True;
    end
    else if Ext = '.PX' then
    begin
      if HasPX then raise EDBParadoxFamilyShapeError.Create('Duplicate .PX member.');
      HasPX := True;
    end
    else if Ext = '.MB' then
    begin
      if HasMB then raise EDBParadoxFamilyShapeError.Create('Duplicate .MB member.');
      HasMB := True;
    end
    else if Ext = '.X02' then
    begin
      if HasClassicX then raise EDBParadoxFamilyShapeError.Create('Duplicate .X02 member.');
      HasClassicX := True;
    end
    else if Ext = '.Y02' then
    begin
      if HasClassicY then raise EDBParadoxFamilyShapeError.Create('Duplicate .Y02 member.');
      HasClassicY := True;
    end
    else
    begin
      N := XGIndex(Ext, 'X');
      if N >= 0 then
      begin
        if SeenX[N] then
          raise EDBParadoxFamilyShapeError.CreateFmt('Duplicate .XG%d member.', [N]);
        SeenX[N] := True;
        Inc(XCount);
      end
      else
      begin
        N := XGIndex(Ext, 'Y');
        if N < 0 then
          raise EDBParadoxFamilyShapeError.CreateFmt('Unknown family member "%s".', [Extensions[Index]]);
        if SeenY[N] then
          raise EDBParadoxFamilyShapeError.CreateFmt('Duplicate .YG%d member.', [N]);
        SeenY[N] := True;
      end;
    end;
  end;
  if not HasDB or not HasPX then
    raise EDBParadoxFamilyShapeError.Create('A family must contain .DB and .PX.');
  if HasClassicX <> HasClassicY then
    raise EDBParadoxFamilyShapeError.Create('Classic .X02/.Y02 pair is incomplete.');
  if HasClassicX and (XCount = 0) then
    raise EDBParadoxFamilyShapeError.Create(
      'A classic index without an XG/YG pair is not supported.');
  for Index := 0 to 7 do
    if SeenX[Index] <> SeenY[Index] then
      raise EDBParadoxFamilyShapeError.CreateFmt(
        'XG/YG pair %d is incomplete.', [Index]);
  for Index := 0 to XCount - 1 do
    if not SeenX[Index] then
      raise EDBParadoxFamilyShapeError.CreateFmt('The XG/YG family has a gap at pair %d.', [Index]);
  if XCount > 8 then
    raise EDBParadoxFamilyShapeError.Create('More than eight XG/YG pairs are not supported.');

  Result := nil;
  SetLength(Result, 2 + Ord(HasMB) + XCount * 2 + 2 * Ord(HasClassicX));
  Result[0] := '.DB';
  Result[1] := '.PX';
  N := 2;
  if HasMB then
  begin
    Result[N] := '.MB';
    Inc(N);
  end;
  for Index := 0 to XCount - 1 do
  begin
    Result[N] := '.XG' + IntToStr(Index);
    Result[N + 1] := '.YG' + IntToStr(Index);
    Inc(N, 2);
  end;
  if HasClassicX then
  begin
    Result[N] := '.X02';
    Result[N + 1] := '.Y02';
  end;
end;

end.
