unit AHNFamilienname;

{$mode objfpc}{$H+}
{$codepage utf8}

interface

type
  TNamexFamiliennameArt = (nfaKeiner, nfaVerheiratet, nfaMarried,
    nfaGeklammert);
  TNamexTeile = record
    Alias, Familienname: string;
    Art: TNamexFamiliennameArt;
  end;

procedure ZerlegeNamex(const ANamex: string; out ATeile: TNamexTeile);
function SetzeNamexAlias(const ANamex, AAlias: string): string;
function SetzeNamexFamilienname(const ANamex, AFamilienname: string): string;
function KuerzeNamex(const ANamex: string; AMaxLaenge: Integer): string;

implementation

uses SysUtils;

function LetztesToken(const AText, AToken: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := Length(AText) - Length(AToken) + 1 downto 1 do
    if SameText(Copy(AText, I, Length(AToken)), AToken) then
    begin
      Result := I;
      Exit;
    end;
end;

function TokenFuer(ATyp: TNamexFamiliennameArt): string;
begin
  case ATyp of
    nfaVerheiratet: Result := ' verh. ';
    nfaMarried: Result := ' marr. ';
  else
    Result := '';
  end;
end;

function NormalisiereNamensliste(const AWert: string): string;
var
  I: Integer;
  Leerzeichen: Boolean;
  S: string;
begin
  Result := '';
  S := Trim(AWert);
  Leerzeichen := False;
  for I := 1 to Length(S) do
  begin
    if S[I] in [';', ','] then
    begin
      while (Result <> '') and (Result[Length(Result)] = ' ') do
        Delete(Result, Length(Result), 1);
      if (Result = '') or (Result[Length(Result)] <> ',') then
        Result := Result + ',';
      Leerzeichen := True;
    end
    else if S[I] <= ' ' then
      Leerzeichen := True
    else
    begin
      if Leerzeichen and (Result <> '') and
         (Result[Length(Result)] <> ',') then
        Result := Result + ' ';
      if Leerzeichen and (Result <> '') and
         (Result[Length(Result)] = ',') then
        Result := Result + ' ';
      Result := Result + S[I];
      Leerzeichen := False;
    end;
  end;
end;

procedure ZerlegeNamex(const ANamex: string; out ATeile: TNamexTeile);
var
  VerhPos, MarrPos, KlammerPos: Integer;
  S, VerhToken, MarrToken: string;
begin
  S := TrimLeft(ANamex);
  ATeile.Alias := NormalisiereNamensliste(S);
  ATeile.Familienname := '';
  ATeile.Art := nfaKeiner;
  VerhToken := ' verh. ';
  MarrToken := ' marr. ';
  VerhPos := LetztesToken(S, VerhToken);
  MarrPos := LetztesToken(S, MarrToken);
  if (VerhPos = 0) and (Pos('verh. ', LowerCase(S)) = 1) then
  begin
    VerhPos := 1;
    VerhToken := 'verh. ';
  end;
  if (MarrPos = 0) and (Pos('marr. ', LowerCase(S)) = 1) then
  begin
    MarrPos := 1;
    MarrToken := 'marr. ';
  end;
  if (VerhPos > 0) or (MarrPos > 0) then
  begin
    if VerhPos > MarrPos then
    begin
      ATeile.Art := nfaVerheiratet;
      ATeile.Alias := NormalisiereNamensliste(
        Copy(S, 1, VerhPos - 1));
      ATeile.Familienname := NormalisiereNamensliste(Copy(S,
        VerhPos + Length(VerhToken), MaxInt));
    end
    else
    begin
      ATeile.Art := nfaMarried;
      ATeile.Alias := NormalisiereNamensliste(
        Copy(S, 1, MarrPos - 1));
      ATeile.Familienname := NormalisiereNamensliste(Copy(S,
        MarrPos + Length(MarrToken), MaxInt));
    end;
    Exit;
  end;

  S := Trim(S);
  if (S <> '') and (S[Length(S)] = ')') then
  begin
    KlammerPos := LetztesToken(S, '(');
    if KlammerPos > 0 then
    begin
      ATeile.Art := nfaGeklammert;
      ATeile.Alias := NormalisiereNamensliste(Copy(S, 1, KlammerPos - 1));
      ATeile.Familienname := NormalisiereNamensliste(Copy(S, KlammerPos + 1,
        Length(S) - KlammerPos - 1));
    end;
  end;
end;

function VerbindeNamex(const AAlias, AFamilienname: string;
  AArt: TNamexFamiliennameArt): string;
var
  Alias, Familienname: string;
begin
  Alias := NormalisiereNamensliste(AAlias);
  Familienname := NormalisiereNamensliste(AFamilienname);
  Result := Alias;
  if Familienname = '' then Exit;
  if AArt = nfaGeklammert then
  begin
    if Result <> '' then Result := Result + ' ';
    Result := Result + '(' + Familienname + ')';
  end
  else
  begin
    if AArt = nfaKeiner then AArt := nfaVerheiratet;
    if Result = '' then
      Result := Copy(TokenFuer(AArt), 2, MaxInt) + Familienname
    else
      Result := Result + TokenFuer(AArt) + Familienname;
  end;
end;

function SetzeNamexAlias(const ANamex, AAlias: string): string;
var
  Teile: TNamexTeile;
begin
  ZerlegeNamex(ANamex, Teile);
  Result := VerbindeNamex(AAlias, Teile.Familienname, Teile.Art);
end;

function SetzeNamexFamilienname(const ANamex, AFamilienname: string): string;
var
  Teile: TNamexTeile;
begin
  ZerlegeNamex(ANamex, Teile);
  Result := VerbindeNamex(Teile.Alias, AFamilienname, Teile.Art);
end;

function KuerzeNamex(const ANamex: string; AMaxLaenge: Integer): string;
var
  Teile: TNamexTeile;
  Token, Familienname, Alias: string;
  Verfuegbar: Integer;
begin
  if AMaxLaenge <= 0 then
  begin
    Result := '';
    Exit;
  end;
  if Length(ANamex) <= AMaxLaenge then
  begin
    Result := ANamex;
    Exit;
  end;
  ZerlegeNamex(ANamex, Teile);
  Familienname := Teile.Familienname;
  Alias := Teile.Alias;
  if Familienname = '' then
  begin
    Result := Copy(Alias, 1, AMaxLaenge);
    Exit;
  end;
  if Teile.Art = nfaGeklammert then
    if Alias = '' then Token := '()' else Token := ' ()'
  else
  begin
    if Teile.Art = nfaKeiner then Teile.Art := nfaVerheiratet;
    Token := TokenFuer(Teile.Art);
    if Alias = '' then Delete(Token, 1, 1);
  end;
  Verfuegbar := AMaxLaenge - Length(Token);
  if Verfuegbar < 0 then
  begin
    Result := Copy(Familienname, 1, AMaxLaenge);
    Exit;
  end;
  if Length(Familienname) > Verfuegbar then
  begin
    Alias := '';
    if (Token <> '') and (Token[1] = ' ') then Delete(Token, 1, 1);
    Verfuegbar := AMaxLaenge - Length(Token);
    Familienname := Copy(Familienname, 1, Verfuegbar);
  end
  else
  begin
    Verfuegbar := Verfuegbar - Length(Familienname);
    Alias := Copy(Alias, 1, Verfuegbar);
  end;
  Result := VerbindeNamex(Alias, Familienname, Teile.Art);
  Result := Copy(Result, 1, AMaxLaenge);
end;

end.
