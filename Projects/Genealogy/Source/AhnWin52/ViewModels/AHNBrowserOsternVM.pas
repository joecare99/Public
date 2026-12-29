unit AHNBrowserOsternVM;

{$mode objfpc}{$H+}

interface

uses GregorianCalendarModel;

const
  ErstesOsterjahr = CalendarFirstSupportedYear;
  LetztesOsterjahr = CalendarLastSupportedYear;
  AnzahlSonntage = 18;

type
  TOsterSonntag = record
    Name: string;
    Datum: TDateTime;
  end;
  TOsterSonntage = array[1..AnzahlSonntage] of TOsterSonntag;

  TForm10ViewModel = class
  public
    class function OsterDatum(AJahr: Integer): TDateTime; static;
    class function ErsterSonntag(AJahr: Integer): TDateTime; static;
    class function SonntagsName(AIndex: Integer): string; static;
    class function Sonntage(AJahr: Integer): TOsterSonntage; static;
  end;

implementation

uses SysUtils;

class function TForm10ViewModel.OsterDatum(AJahr: Integer): TDateTime;
begin
  Result := CalculateGregorianEasterDate(AJahr);
end;

class function TForm10ViewModel.ErsterSonntag(AJahr: Integer): TDateTime;
begin
  Result := OsterDatum(AJahr) - 63;
end;

class function TForm10ViewModel.SonntagsName(AIndex: Integer): string;
const
  Namen: array[1..AnzahlSonntage] of string = (
    'Septuagesima', 'Sexagesima', 'Estomihi', 'Invocavit',
    'Reminiscere', 'Oculi', 'Laetare', 'Judica', 'Palmarum',
    'Ostern', 'Quasimodo', 'Misericordia', 'Jubilate', 'Cantate',
    'Rogate', 'Exaudi', 'Pfingsten', 'Trinitatis');
begin
  if (AIndex >= Low(Namen)) and (AIndex <= High(Namen)) then
    Result := Namen[AIndex]
  else
    Result := '';
end;

class function TForm10ViewModel.Sonntage(AJahr: Integer): TOsterSonntage;
var
  I: Integer;
  Datum: TDateTime;
begin
  Datum := ErsterSonntag(AJahr);
  for I := Low(Result) to High(Result) do
  begin
    Result[I].Name := SonntagsName(I);
    Result[I].Datum := Datum;
    Datum := Datum + 7;
  end;
end;

end.
