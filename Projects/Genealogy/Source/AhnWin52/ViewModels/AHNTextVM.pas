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
  SysUtils;

class function TTextViewModel.Titel(const AName, AVorname, AGebjahr,
  ATaufjahr, AStjahr, ABegjahr: AnsiString): AnsiString;
begin
  Result := 'Text zu:  ' + AName + ' ' + AVorname;
  if Trim(AGebjahr) <> '' then
    Result := Result + ' * ' + AGebjahr
  else if Trim(ATaufjahr) <> '' then
    Result := Result + ' ~ ' + ATaufjahr
  else if Trim(AStjahr) <> '' then
    Result := Result + ' + ' + AStjahr
  else if Trim(ABegjahr) <> '' then
    Result := Result + ' # ' + ABegjahr;
end;

end.
