unit AHNOFBArbeitsmodell;

interface

type
  TOFBSortierPerson = record
    Vornamen, Gebjahr, Gebmonat, Gebtag: AnsiString;
    Taufjahr, Taufmonat, Tauftag: AnsiString;
  end;

function OFBPersonSortierwert(const APerson: TOFBSortierPerson;
  ANachVornamen, ANachGeburt, ANurVornamen: Boolean;
  out AWert: AnsiString): Boolean;

implementation

uses SysUtils;

function OFBPersonSortierwert(const APerson: TOFBSortierPerson;
  ANachVornamen, ANachGeburt, ANurVornamen: Boolean;
  out AWert: AnsiString): Boolean;
begin
  Result := ANachVornamen or ANachGeburt;
  AWert := '';
  if ANachVornamen then
  begin
    AWert := APerson.Vornamen;
    if not ANurVornamen then
      AWert := AWert + APerson.Gebjahr + APerson.Taufjahr;
  end;
  if ANachGeburt then
    if Trim(APerson.Gebjahr) <> '' then
      AWert := APerson.Gebjahr + APerson.Gebmonat + APerson.Gebtag
    else
      AWert := APerson.Taufjahr + APerson.Taufmonat + APerson.Tauftag;
end;

end.
