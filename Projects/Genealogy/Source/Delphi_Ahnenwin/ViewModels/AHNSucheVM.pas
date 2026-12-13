unit AHNSucheVM;

{-------------------------------------------------------------------------------
  Reine Suchregeln fuer den versteckten Personentab. Kein Bezug zu Controls,
  Forms, BDE, Host oder Ereignislisten.
-------------------------------------------------------------------------------}

interface

uses
  AHNViewModel, AHNSucheAktionen;

type
  TSucheViewModel = class(TViewModelBase)
  public
    class function IndexName: AnsiString; static;
    class function TitelAus(AArt: TSucheTitelArt;
      const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
      AHatPartner: Boolean): AnsiString; static;
    class function TitelVerwandt(const AName, AVorname: AnsiString): AnsiString; static;
    class function TitelVerbindung(const AName, AVorname: AnsiString): AnsiString; static;
    class function TitelKind(const AName, AVorname: AnsiString;
      const APartnerName, APartnerVorname: AnsiString;
      AHatPartner: Boolean): AnsiString; static;
    class function TitelVater(const AName, AVorname: AnsiString): AnsiString; static;
    class function TitelMutter(const AName, AVorname: AnsiString): AnsiString; static;
  end;

implementation

class function TSucheViewModel.IndexName: AnsiString;
begin
  Result := SUCHE_INDEX_NAME;
end;

class function TSucheViewModel.TitelAus(AArt: TSucheTitelArt;
  const AName, AVorname, APartnerName, APartnerVorname: AnsiString;
  AHatPartner: Boolean): AnsiString;
begin
  case AArt of
    staVerwandt:   Result := TitelVerwandt(AName, AVorname);
    staVerbindung: Result := TitelVerbindung(AName, AVorname);
    staKind:       Result := TitelKind(AName, AVorname, APartnerName,
                     APartnerVorname, AHatPartner);
    staVater:      Result := TitelVater(AName, AVorname);
    staMutter:     Result := TitelMutter(AName, AVorname);
  else
    Result := '';
  end;
end;

class function TSucheViewModel.TitelVerwandt(const AName,
  AVorname: AnsiString): AnsiString;
begin
  { Verwandtschaft1Click: ucase() of the surname is done by the host. }
  Result := 'Ist ' + AName + ' ' + AVorname + ' blutsverwandt mit:';
end;

class function TSucheViewModel.TitelVerbindung(const AName,
  AVorname: AnsiString): AnsiString;
begin
  Result := 'Verbindung von ' + AName + ' ' + AVorname;
end;

class function TSucheViewModel.TitelKind(const AName, AVorname,
  APartnerName, APartnerVorname: AnsiString; AHatPartner: Boolean): AnsiString;
begin
  Result := 'Kind von ' + AName + ' ' + AVorname;
  if AHatPartner then
    Result := Result + ' u. ' + APartnerName + ' ' + APartnerVorname;
end;

class function TSucheViewModel.TitelVater(const AName,
  AVorname: AnsiString): AnsiString;
begin
  Result := 'Vater von ' + AName + ' ' + AVorname;
end;

class function TSucheViewModel.TitelMutter(const AName,
  AVorname: AnsiString): AnsiString;
begin
  Result := 'Mutter von ' + AName + ' ' + AVorname;
end;

end.
