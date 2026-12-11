unit AHNTextVM;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): pure preparation for the "Text" tab.

  TForm1.TabSheet6Enter (005E28CC) only built the caption of Label21.  The
  rule is moved here unchanged: "Text zu:  " plus first name and surname,
  followed by the first non-empty of birth/baptism/death/burial year.  The
  test uses Trim on the year, the concatenation uses the raw field value.
  No Controls, Forms or BDE references.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel;

type
  TTextViewModel = class(TViewModelBase)
  public
    class function Titel(const AName, AVorname, AGebjahr, ATaufjahr,
      AStjahr, ABegjahr: AnsiString): AnsiString; static;
  end;

implementation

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
