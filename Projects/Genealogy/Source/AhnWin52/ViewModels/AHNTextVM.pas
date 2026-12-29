unit AHNTextVM;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TTextViewModel = class
  public
    class function Titel(const AName, AVorname, AGebjahr, ATaufjahr,
      AStjahr, ABegjahr: AnsiString): AnsiString; static;
  end;

implementation

uses
  SysUtils, AHNLebensdatenUIStrings;

class function TTextViewModel.Titel(const AName, AVorname, AGebjahr,
  ATaufjahr, AStjahr, ABegjahr: AnsiString): AnsiString;
begin
  Result := 'Text zu:  ' + AName + ' ' + AVorname;
  if Trim(AGebjahr) <> '' then
    Result := Result + LebensdatenGeburt + AGebjahr
  else if Trim(ATaufjahr) <> '' then
    Result := Result + LebensdatenTaufe + ATaufjahr
  else if Trim(AStjahr) <> '' then
    Result := Result + LebensdatenTod + AStjahr
  else if Trim(ABegjahr) <> '' then
    Result := Result + LebensdatenBestattung + ABegjahr;
end;

end.
