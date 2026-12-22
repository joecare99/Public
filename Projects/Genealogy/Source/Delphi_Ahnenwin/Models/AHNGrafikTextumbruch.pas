unit AHNGrafikTextumbruch;

interface

uses Classes;

type
  TGrafikTextbreite = function(const AText: AnsiString;
    AFett: Boolean): Integer of object;

procedure ZerlegeGrafikzeilen(AAusgang, AZiel: TStrings; ABreite: Integer;
  AMessen: TGrafikTextbreite);

implementation

uses SysUtils;

procedure ZerlegeGrafikzeilen(AAusgang, AZiel: TStrings; ABreite: Integer;
  AMessen: TGrafikTextbreite);
var
  I, J, Trennstelle: Integer;
  Zeile, Teil: AnsiString;
  Fett: Boolean;

  function LetzteTrennstelle(const AText: AnsiString): Integer;
  var
    K: Integer;
  begin
    Result := 0;
    for K := 1 to Length(AText) - 1 do
      if AText[K] in [' ', ',', '-', '.'] then
      begin
        if AMessen(Copy(AText, 1, K - 1), Fett) < ABreite - 5 then
          Result := K
        else
          Break;
      end;
  end;

  procedure WeiterenTeilSchreiben(AMarkieren: Boolean);
  begin
    if Trennstelle <= 0 then Trennstelle := 1;
    Teil := Copy(Zeile, 1, Trennstelle);
    if AMarkieren and Fett then Teil := Teil + '#';
    if Trim(Teil) <> '' then AZiel.Add(Teil);
    Zeile := Trim(Copy(Zeile, Trennstelle + 1, Length(Zeile)));
  end;

begin
  AZiel.Clear;
  for I := 0 to AAusgang.Count - 1 do
  begin
    Zeile := AAusgang[I];
    Fett := I = 0;
    if AMessen(Zeile, Fett) < ABreite - 5 then
    begin
      AZiel.Add(Zeile);
      Continue;
    end;
    if (Pos(' ', Zeile) = 0) and (Pos(',', Zeile) = 0) and
       (Pos('-', Zeile) = 0) and (Pos('.', Zeile) = 0) then
      Continue;
    Trennstelle := LetzteTrennstelle(Zeile);
    WeiterenTeilSchreiben(False);
    while Trim(Zeile) <> '' do
    begin
      if AMessen(Zeile, Fett) < ABreite - 5 then
        Trennstelle := Length(Zeile) + 1
      else
      begin
        J := LetzteTrennstelle(Zeile);
        if J > 0 then Trennstelle := J
        else if Trennstelle <= 0 then Trennstelle := 1;
      end;
      WeiterenTeilSchreiben(True);
    end;
  end;
end;

end.
