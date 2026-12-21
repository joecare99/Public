unit AHNOFBRegister;

interface

function OFBRegisterName(const AName, AVorname, AGeburtsjahr: AnsiString;
  AMitVorname, AMitJahr: Boolean; APosition: Integer): AnsiString;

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

end.
