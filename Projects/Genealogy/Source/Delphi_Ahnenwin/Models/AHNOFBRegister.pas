unit AHNOFBRegister;

interface

function OFBRegisterName(const AName, AVorname, AGeburtsjahr: AnsiString;
  AMitVorname, AMitJahr: Boolean; APosition: Integer): AnsiString;
function OFBRegisterPerson(const AName, AVorname, AGeburtsjahr: AnsiString;
  AMitVorname, AMitJahr, AKind: Boolean; APosition: Integer): AnsiString;

implementation

uses SysUtils, AHNHelpers, AHNImportExportFormatStrings;

function OFBRegisterName(const AName, AVorname, AGeburtsjahr: AnsiString;
  AMitVorname, AMitJahr: Boolean; APosition: Integer): AnsiString;
begin
  Result := '';
  if Trim(AName) = '' then Exit;
  Result := AName;
  if AMitVorname then
  begin
    Result := Result + ' ' + AVorname;
    if AMitJahr then
      Result := Result + IEOFBGeburtsmarke + AGeburtsjahr;
  end;
  Result := Result + ZahlRechts6(APosition);
end;

function OFBRegisterPerson(const AName, AVorname, AGeburtsjahr: AnsiString;
  AMitVorname, AMitJahr, AKind: Boolean; APosition: Integer): AnsiString;
var
  JahrVorhanden: Boolean;
begin
  if AKind then
    JahrVorhanden := Trim(AGeburtsjahr) <> ''
  else
    JahrVorhanden := AGeburtsjahr > ' ';
  Result := OFBRegisterName(AName, AVorname, AGeburtsjahr, AMitVorname,
    AMitJahr and JahrVorhanden, APosition);
end;

end.
