unit AHNOFBArbeitsmodell;

interface

uses AHNOFBArbeitsvertrag;

function StandardOFBArbeitsregeln: TOFBArbeitsregeln;
function OFBPersonSortierwert(const APerson: TOFBSortierPerson;
  ANachVornamen, ANachGeburt, ANurVornamen: Boolean;
  out AWert: AnsiString): Boolean;
function OFBEheSortierwert(const AEhe: TOFBSortierEhe; AWeiblich: Boolean;
  out AWert: AnsiString): Boolean;
function OFBHeimatkennung(const AKommentar: AnsiString;
  out AWert: AnsiString): Boolean;

implementation

uses SysUtils, AHNVirtuelleFelder, AHNImportExportFormatStrings;

function StandardOFBArbeitsregeln: TOFBArbeitsregeln;
begin
  Result.PersonSortieren := OFBPersonSortierwert;
  Result.EheSortieren := OFBEheSortierwert;
  Result.HeimatLesen := OFBHeimatkennung;
end;

function OFBHeimatkennung(const AKommentar: AnsiString;
  out AWert: AnsiString): Boolean;
var
  Sichtbar: AnsiString;
  Position: Integer;
begin
  Sichtbar := SichtbarerKommentar(AKommentar);
  Position := Pos(IEOFBHeimatmarke, Sichtbar);
  Result := Position > 0;
  if Result then AWert := Copy(Sichtbar, Position + 3, 4)
  else AWert := '';
end;

function OFBEheSortierwert(const AEhe: TOFBSortierEhe; AWeiblich: Boolean;
  out AWert: AnsiString): Boolean;
begin
  Result := True;
  if Trim(AEhe.Sajahr) <> '' then
    AWert := AEhe.Sajahr + AEhe.Samonat + AEhe.Satag
  else if not AWeiblich or (Trim(AEhe.Hjahr) <> '') then
    AWert := AEhe.Hjahr + AEhe.Hmonat + AEhe.Htag
  else
  begin
    AWert := '';
    Result := False;
  end;
end;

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
