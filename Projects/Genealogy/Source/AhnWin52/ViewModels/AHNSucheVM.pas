unit AHNSucheVM;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHNSucheAktionen;

type
  TSucheViewModel = class
  public
    class function IndexName: string; static;
    class function TitelAus(AArt: TSucheTitelArt;
      const AName, AVorname, APartnerName, APartnerVorname: string;
      AHatPartner: Boolean): string; static;
    class function TitelVerwandt(const AName, AVorname: string): string; static;
    class function TitelVerbindung(const AName, AVorname: string): string; static;
    class function TitelKind(const AName, AVorname, APartnerName,
      APartnerVorname: string; AHatPartner: Boolean): string; static;
    class function TitelVater(const AName, AVorname: string): string; static;
    class function TitelMutter(const AName, AVorname: string): string; static;
  end;

implementation

class function TSucheViewModel.IndexName: string;
begin
  Result := SUCHE_INDEX_NAME;
end;

class function TSucheViewModel.TitelAus(AArt: TSucheTitelArt;
  const AName, AVorname, APartnerName, APartnerVorname: string;
  AHatPartner: Boolean): string;
begin
  case AArt of
    staVerwandt: Result := TitelVerwandt(AName, AVorname);
    staVerbindung: Result := TitelVerbindung(AName, AVorname);
    staKind: Result := TitelKind(AName, AVorname, APartnerName,
      APartnerVorname, AHatPartner);
    staVater: Result := TitelVater(AName, AVorname);
    staMutter: Result := TitelMutter(AName, AVorname);
  else
    Result := '';
  end;
end;

class function TSucheViewModel.TitelVerwandt(const AName,
  AVorname: string): string;
begin
  Result := 'Ist ' + AName + ' ' + AVorname + ' blutsverwandt mit:';
end;

class function TSucheViewModel.TitelVerbindung(const AName,
  AVorname: string): string;
begin
  Result := 'Verbindung von ' + AName + ' ' + AVorname;
end;

class function TSucheViewModel.TitelKind(const AName, AVorname,
  APartnerName, APartnerVorname: string; AHatPartner: Boolean): string;
begin
  Result := 'Kind von ' + AName + ' ' + AVorname;
  if AHatPartner then
    Result := Result + ' u. ' + APartnerName + ' ' + APartnerVorname;
end;

class function TSucheViewModel.TitelVater(const AName,
  AVorname: string): string;
begin
  Result := 'Vater von ' + AName + ' ' + AVorname;
end;

class function TSucheViewModel.TitelMutter(const AName,
  AVorname: string): string;
begin
  Result := 'Mutter von ' + AName + ' ' + AVorname;
end;

end.
