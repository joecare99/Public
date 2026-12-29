unit AHNVerwandtschaftsFormat;

interface

procedure FormatiereGrafikNummer(AValue: Integer; var AResult: AnsiString);
procedure GrafikGrossbuchstaben(AIn: AnsiString; var AOut: AnsiString);
procedure FormatiereGrafikDatum(AIn: AnsiString; var AErgebnis: AnsiString);
function GrafikNameMitBekenntnis(const AName, ABekenntnis,
  AVorname: AnsiString): AnsiString;
function GrafikSichtbarerName(const AText: AnsiString): AnsiString;
function GrafikTrim(const AText: AnsiString): AnsiString;
function GrafikNachfahrenKennung(ANummer: Integer; const AID: AnsiString;
  AMitNummer, AMitID: Boolean): AnsiString;
function GrafikVorfahrenKennung(ANummer: Integer; const AID: AnsiString;
  AKekuleLo, AKekuleHi: Cardinal; AKekuleW: Word;
  AMitKekule, AMitNummer, AMitID: Boolean): AnsiString;

implementation

uses SysUtils, StrUtils, LazUTF8;

function GrafikVorfahrenKennung(ANummer: Integer; const AID: AnsiString;
  AKekuleLo, AKekuleHi: Cardinal; AKekuleW: Word;
  AMitKekule, AMitNummer, AMitID: Boolean): AnsiString;
var
  Bits: packed record Lo, Hi: Cardinal; W: Word; end;
  Kekule: Extended absolute Bits;
begin
  Result := '';
  if AMitKekule then
  begin
    Bits.Lo := AKekuleLo;
    Bits.Hi := AKekuleHi;
    Bits.W := AKekuleW;
    Result := 'K: ' + FloatToStr(Kekule);
  end;
  if AMitNummer then
  begin
    if Result <> '' then Result := Result + ' ';
    Result := Result + 'DS: ' + IntToStr(ANummer);
  end;
  if AMitID and (AID > ' ') then
  begin
    if Result = '' then
    begin
      Result := 'ID: ' + AID;
    end
    else
      Result := Result + ' ID: ' + AID;
  end;
end;

function GrafikNachfahrenKennung(ANummer: Integer; const AID: AnsiString;
  AMitNummer, AMitID: Boolean): AnsiString;
begin
  Result := '';
  if AMitNummer then Result := 'DS: ' + IntToStr(ANummer);
  if AMitID and (Length(AID) > 0) then
  begin
    if Result <> '' then Result := Result + ' ';
    Result := Result + 'ID: ' + AID;
  end;
end;

function GrafikNameMitBekenntnis(const AName, ABekenntnis,
  AVorname: AnsiString): AnsiString;
begin
  Result := AName;
  if Trim(AVorname) <> '' then
    Result := Result + ', '  + AVorname;
  if Trim(ABekenntnis) <> '' then
    Result := Result + #1 + ' (' + Trim(ABekenntnis) + ')'+ #2  ;
end;

function GrafikSichtbarerName(const AText: AnsiString): AnsiString;
var
  NoBreakSpace: UTF8String;
begin
  Result := StringReplace(AText, #1, '', [rfReplaceAll]);
  Result := StringReplace(Result, #2, '', [rfReplaceAll]);
  NoBreakSpace := '';
  SetLength(NoBreakSpace, 2);
  NoBreakSpace[1] := AnsiChar($C2);
  NoBreakSpace[2] := AnsiChar($A0);
  Result := StringReplace(Result, NoBreakSpace, ' ', [rfReplaceAll]);
end;

function GrafikTrim(const AText: AnsiString): AnsiString;
var
  Anfang, Ende: Integer;
begin
  Anfang := 1;
  Ende := Length(AText);
  while (Anfang <= Ende) and (AText[Anfang] <= ' ') and
    not (AText[Anfang] in [#1, #2]) do Inc(Anfang);
  while (Ende >= Anfang) and (AText[Ende] <= ' ') and
    not (AText[Ende] in [#1, #2]) do Dec(Ende);
  Result := Copy(AText, Anfang, Ende - Anfang + 1);
end;

procedure FormatiereGrafikNummer(AValue: Integer; var AResult: AnsiString);
var
  s: AnsiString;
begin
  s := '000000' + IntToStr(AValue);
  AResult := Copy(s, Length(s) - 5, 6);
end;

procedure GrafikGrossbuchstaben(AIn: AnsiString; var AOut: AnsiString);
begin
  AOut := UTF8UpperCase(AIn);
end;

procedure FormatiereGrafikDatum(AIn: AnsiString; var AErgebnis: AnsiString);
var
  s: AnsiString;
  i: Integer;
begin
  AErgebnis := AIn;
  s := AIn;
  if Trim(s) = '..' then
  begin
    AErgebnis := '';
    Exit;
  end;
  if Copy(s, 1, 2) = 'HK' then
  begin
    AErgebnis := 'HK ' + Copy(s, 4, 7);
    Exit;
  end;
  if Pos('vo.r', s) > 0 then
  begin
    AErgebnis := Copy(s, 1, 2) + Copy(s, 4, 1) + ' ' + RightStr(s, 4);
    Exit;
  end;
  if Pos('na.ch', s) > 0 then
  begin
    AErgebnis := Copy(s, 1, 2) + Copy(s, 4, 2) + ' ' + RightStr(s, 4);
    Exit;
  end;
  if Trim(s) = '' then
    Exit;
  AErgebnis := '';
  while (Length(s) > 0) and ((s[1] = '.') or (s[1] = ' ')) do
    s := Copy(s, 2, 9);
  AErgebnis := s;
  if (Length(s) > 0) and (s[1] > '9') then
  begin
    AErgebnis := '';
    for i := 1 to Length(s) do
      if s[i] <> '.' then
        AErgebnis := AErgebnis + s[i];
    if Length(AErgebnis) > 0 then
      for i := 1 to Length(AErgebnis) do
        if AErgebnis[i] < ':' then
        begin
          Insert(' ', AErgebnis, i);
          Break;
        end;
  end;
end;

end.
