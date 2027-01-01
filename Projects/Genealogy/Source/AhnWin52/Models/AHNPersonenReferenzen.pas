unit AHNPersonenReferenzen;

{$mode objfpc}{$H+}

interface

uses Classes, SysUtils;

type
  TPersonenReferenzAufloesen = function(ANummer: LongInt): string of object;

function PersonenReferenzNummer(const AEintrag: string): LongInt;
function PersonenReferenzZusatz(const AEintrag: string): string;
procedure ZerlegePersonenReferenzen(const AWert: string; AEintraege: TStrings);
function FuegePersonenReferenzHinzu(const AWert: string; ANummer: LongInt;
  const AAnzeige: string): string;
function EntfernePersonenreferenzBei(const AWert: string;
  APosition: Integer): string;
function FormatierePersonenReferenzen(const AWert: string;
  AAufloesen: TPersonenReferenzAufloesen): string;

implementation

function PersonenReferenzNummer(const AEintrag: string): LongInt;
var
  S: string;
  I: Integer;
begin
  Result := 0;
  S := Trim(AEintrag);
  if (Length(S) < 2) or (S[1] <> '#') then Exit;
  I := 2;
  while (I <= Length(S)) and (S[I] in ['0'..'9']) do Inc(I);
  if (I = 2) or ((I <= Length(S)) and (S[I] > ' ')) then Exit;
  Result := StrToIntDef(Copy(S, 2, I - 2), 0);
end;

function PersonenReferenzZusatz(const AEintrag: string): string;
var
  S: string;
  I: Integer;
begin
  Result := '';
  S := Trim(AEintrag);
  if PersonenReferenzNummer(S) <= 0 then Exit;
  I := 2;
  while (I <= Length(S)) and (S[I] in ['0'..'9']) do Inc(I);
  Result := Trim(Copy(S, I, MaxInt));
end;

procedure ZerlegePersonenReferenzen(const AWert: string; AEintraege: TStrings);
var
  Anfang, I: Integer;
begin
  if AEintraege = nil then
    raise Exception.Create('AEintraege is required.');
  AEintraege.Clear;
  Anfang := 1;
  for I := 1 to Length(AWert) + 1 do
    if (I > Length(AWert)) or (AWert[I] = ';') then
    begin
      if Trim(Copy(AWert, Anfang, I - Anfang)) <> '' then
        AEintraege.Add(Trim(Copy(AWert, Anfang, I - Anfang)));
      Anfang := I + 1;
    end;
end;

function FuegePersonenReferenzHinzu(const AWert: string; ANummer: LongInt;
  const AAnzeige: string): string;
var
  Eintraege: TStringList;
  I: Integer;
  Eintrag: string;
begin
  if ANummer <= 0 then
    raise EArgumentOutOfRangeException.Create('ANummer');
  Eintraege := TStringList.Create;
  try
    ZerlegePersonenReferenzen(AWert, Eintraege);
    for I := 0 to Eintraege.Count - 1 do
      if PersonenReferenzNummer(Eintraege[I]) = ANummer then
      begin
        Result := AWert;
        Exit;
      end;
  finally
    Eintraege.Free;
  end;
  Eintrag := '#' + IntToStr(ANummer);
  if Trim(AAnzeige) <> '' then
    Eintrag := Eintrag + ' ' + Trim(AAnzeige);
  if Trim(AWert) = '' then
    Result := Eintrag
  else
    Result := Trim(AWert) + '; ' + Eintrag;
end;

function EntfernePersonenreferenzBei(const AWert: string;
  APosition: Integer): string;
var
  Anfang, Ende, Trenner, I, Cursor: Integer;
  Gefunden: Boolean;
begin
  Result := AWert;
  if AWert = '' then Exit;
  Cursor := APosition + 1;
  if Cursor < 1 then Cursor := 1;
  if Cursor > Length(AWert) then Cursor := Length(AWert);
  Anfang := 1;
  Ende := 0;
  Gefunden := False;
  while Anfang <= Length(AWert) do
  begin
    Trenner := Pos(';', Copy(AWert, Anfang, MaxInt));
    if Trenner = 0 then
      Ende := Length(AWert)
    else
      Ende := Anfang + Trenner - 2;
    if (Cursor >= Anfang) and (Cursor <= Ende + 1) then
    begin
      Gefunden := True;
      Break;
    end;
    if Trenner = 0 then Break;
    Anfang := Ende + 2;
    while (Anfang <= Length(AWert)) and (AWert[Anfang] = ' ') do Inc(Anfang);
  end;
  if not Gefunden then Exit;

  I := Ende + 1;
  if (I <= Length(AWert)) and (AWert[I] = ';') then
  begin
    Inc(I);
    while (I <= Length(AWert)) and (AWert[I] = ' ') do Inc(I);
    Result := Copy(AWert, 1, Anfang - 1) + Copy(AWert, I, MaxInt);
  end
  else if Anfang > 1 then
  begin
    I := Anfang - 1;
    while (I > 1) and (AWert[I - 1] = ' ') do Dec(I);
    if (I > 1) and (AWert[I - 1] = ';') then Dec(I);
    Result := Copy(AWert, 1, I - 1) + Copy(AWert, Ende + 1, MaxInt);
  end
  else
    Result := Copy(AWert, Ende + 1, MaxInt);
end;

function FormatierePersonenReferenzen(const AWert: string;
  AAufloesen: TPersonenReferenzAufloesen): string;
var
  Eintraege: TStringList;
  I, Nummer: Integer;
  Anzeige: string;
begin
  Result := '';
  Eintraege := TStringList.Create;
  try
    ZerlegePersonenReferenzen(AWert, Eintraege);
    for I := 0 to Eintraege.Count - 1 do
    begin
      Nummer := PersonenReferenzNummer(Eintraege[I]);
      if Nummer = 0 then
        Anzeige := Eintraege[I]
      else
      begin
        Anzeige := PersonenReferenzZusatz(Eintraege[I]);
        if (Anzeige = '') and Assigned(AAufloesen) then
          Anzeige := AAufloesen(Nummer);
        if Anzeige = '' then
          Anzeige := Eintraege[I];
      end;
      if Result <> '' then Result := Result + ', ';
      Result := Result + Anzeige;
    end;
  finally
    Eintraege.Free;
  end;
end;

end.
