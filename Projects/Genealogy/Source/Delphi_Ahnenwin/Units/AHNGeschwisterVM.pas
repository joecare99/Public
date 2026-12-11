unit AHNGeschwisterVM;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): pure preparation for the "Geschwister" tab.

  The frame owns the label and the grid; this unit owns the formatting rules
  that were previously inline in TForm1.TabSheet5Enter and TForm1.geschw:
  the centred title, the '*'-separated six-digit chains, the G/H marker and
  the five grid cells.  No Controls, Forms or BDE references; the host keeps
  reading DataModule2 and writes the resulting strings through the frame.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNHelpers;

type
  TGeschwisterZeile = record
    Nummer: AnsiString;
    Name: AnsiString;
    Geburt: AnsiString;
    Sterben: AnsiString;
  end;

  TGeschwisterViewModel = class(TViewModelBase)
  public
    class function Titel(const AName, AVorname, AGebtag, AGebmonat,
      AGebjahr, ATauftag, ATaufmonat, ATaufjahr: AnsiString): AnsiString; static;
    class function NummernKette(ANummer: Integer;
      const AKette: AnsiString): AnsiString; static;
    class function Kennung(const AArt: AnsiString; AMutter,
      AGeschwisterVater, AGeschwisterMutter: Integer;
      const AAktuell: AnsiString): AnsiString; static;
    class function Zeile(ANummer: Integer; const AName, AVorname,
      AGebjahr, ATaufjahr, AStjahr, ABegjahr: AnsiString): TGeschwisterZeile; static;
    class function IstNummerZelle(const AZelle: AnsiString): Boolean; static;
  end;

implementation

class function TGeschwisterViewModel.Titel(const AName, AVorname, AGebtag,
  AGebmonat, AGebjahr, ATauftag, ATaufmonat, ATaufjahr: AnsiString): AnsiString;
begin
  { Original 005E683C: 'Geschwister von: ' + Name + ' ' + Vorname, followed
    by the birth date or - if that is empty - the baptism date. }
  Result := 'Geschwister von: ' + AName + ' ' + AVorname;
  if Trim(AGebjahr) <> '' then
    Result := Result + ' * ' + DatumAusFeldern(AGebtag, AGebmonat, AGebjahr, False)
  else if Trim(ATaufjahr) <> '' then
    Result := Result + ' ~ ' + DatumAusFeldern(ATauftag, ATaufmonat, ATaufjahr, False);
end;

class function TGeschwisterViewModel.NummernKette(ANummer: Integer;
  const AKette: AnsiString): AnsiString;
var
  s: AnsiString;
begin
  { Original geschw/005E683C: six digits plus '*', appended only once. }
  Result := AKette;
  if ANummer <= 0 then
    Exit;
  s := AHNHelpers.Zahl6(ANummer) + '*';
  if Pos(s, Result) = 0 then
    Result := Result + s;
end;

class function TGeschwisterViewModel.Kennung(const AArt: AnsiString;
  AMutter, AGeschwisterVater, AGeschwisterMutter: Integer;
  const AAktuell: AnsiString): AnsiString;
begin
  { Original 'G' = full sibling, 'H' = half sibling; 'S' chains keep the
    date marker passed in AAktuell. }
  Result := AAktuell;
  if AArt <> 'S' then
  begin
    if AArt = 'vater' then
    begin
      if AGeschwisterVater = AMutter then
        Result := 'G'
      else
        Result := 'H';
    end;
    if AArt = 'mutter' then
    begin
      if AGeschwisterMutter = 0 then
        Result := 'G'
      else
        Result := 'H';
    end;
  end;
end;

class function TGeschwisterViewModel.Zeile(ANummer: Integer;
  const AName, AVorname, AGebjahr, ATaufjahr, AStjahr,
  ABegjahr: AnsiString): TGeschwisterZeile;
begin
  { The original tests on <> '' (not Trim) for the four year columns. }
  Result.Nummer := Format('%6s', [IntToStr(ANummer)]);
  Result.Name := AName + ' ' + AVorname;
  if AGebjahr <> '' then
    Result.Geburt := '* ' + AGebjahr
  else if ATaufjahr <> '' then
    Result.Geburt := '~ ' + ATaufjahr
  else
    Result.Geburt := '';
  if AStjahr <> '' then
    Result.Sterben := '+ ' + AStjahr
  else if ABegjahr <> '' then
    Result.Sterben := '# ' + ABegjahr
  else
    Result.Sterben := '';
end;

class function TGeschwisterViewModel.IstNummerZelle(
  const AZelle: AnsiString): Boolean;
begin
  { Original StringGrid4DblClick: if s > ' ' then ... }
  Result := AZelle > ' ';
end;

end.
