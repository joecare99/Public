unit AHNOFBFilterModell;

interface

uses Classes;

type
  TOFBFilter = record
    Namen, Orte, Hofnamen: AnsiString;
    NurHofnamen: Boolean;
  end;

function ErstelleOFBFilter(ANamen, AOrte, AHofnamen: TStrings): TOFBFilter;
function OFBFilterTreffer(const AFilter, AWert: AnsiString): Boolean;
function OFBOrtsfilterTreffer(const AFilter, AOrt1, AOrt2, AOrt3,
  AOrt4: AnsiString): Boolean;
function OFBFilterAuswahl(const AFilter: TOFBFilter;
  AName, AOrt, AHofname: Boolean): Boolean;

implementation

function Filterliste(AWerte: TStrings): AnsiString;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to AWerte.Count - 1 do
    Result := Result + '*' + AWerte[I];
  Result := Result + '*';
end;

function ErstelleOFBFilter(ANamen, AOrte, AHofnamen: TStrings): TOFBFilter;
begin
  Result.Namen := Filterliste(ANamen);
  Result.Orte := Filterliste(AOrte);
  Result.Hofnamen := Filterliste(AHofnamen);
  Result.NurHofnamen := AHofnamen.Count > 0;
end;

function OFBFilterTreffer(const AFilter, AWert: AnsiString): Boolean;
begin
  Result := Pos('*' + AWert + '*', AFilter) > 0;
end;

function OFBOrtsfilterTreffer(const AFilter, AOrt1, AOrt2, AOrt3,
  AOrt4: AnsiString): Boolean;
begin
  Result := OFBFilterTreffer(AFilter, AOrt1) or
    OFBFilterTreffer(AFilter, AOrt2) or OFBFilterTreffer(AFilter, AOrt3) or
    OFBFilterTreffer(AFilter, AOrt4);
end;

function OFBFilterAuswahl(const AFilter: TOFBFilter;
  AName, AOrt, AHofname: Boolean): Boolean;
begin
  if AFilter.Namen = '*' then AName := True;
  if AFilter.Orte = '*' then AOrt := True;
  if AFilter.Hofnamen = '*' then AHofname := True;
  if AFilter.NurHofnamen then
    Result := AHofname
  else if (AFilter.Namen = '*') and (AFilter.Orte = '*') then
    Result := True
  else
    Result := AName and AOrt;
end;

end.
