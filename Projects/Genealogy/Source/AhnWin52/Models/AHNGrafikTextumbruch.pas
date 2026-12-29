unit AHNGrafikTextumbruch;

interface

uses Classes;

type
  TGrafikTextbreite = function(const AText: AnsiString;
    AFett: Boolean): Integer of object;

procedure ZerlegeGrafikzeilen(AAusgang, AZiel: TStrings; ABreite: Integer;
  AMessen: TGrafikTextbreite);

implementation

uses SysUtils, AHNVerwandtschaftsFormat;

procedure ZerlegeGrafikzeilen(AAusgang, AZiel: TStrings; ABreite: Integer;
  AMessen: TGrafikTextbreite);
var
  I, J, Trennstelle: Integer;
  Zeile, Teil: AnsiString;
  Fett, BekenntnisAktiv: Boolean;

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
  var
    K: Integer;
    VorherAktiv: Boolean;
  begin
    if Trennstelle <= 0 then Trennstelle := 1;
    Teil := Copy(Zeile, 1, Trennstelle);
    VorherAktiv := BekenntnisAktiv;
    for K := 1 to Length(Teil) do
      if Teil[K] = #1 then BekenntnisAktiv := True
      else if Teil[K] = #2 then BekenntnisAktiv := False;
    if VorherAktiv then Teil := #1 + Teil;
    if BekenntnisAktiv then Teil := Teil + #2;
    if Trim(GrafikSichtbarerName(Teil)) <> '' then
    begin
      if AMarkieren and Fett then Teil := Teil + '#';
      AZiel.Add(Teil);
    end;
    Zeile := GrafikTrim(Copy(Zeile, Trennstelle + 1, Length(Zeile)));
  end;

begin
  AZiel.Clear;
  for I := 0 to AAusgang.Count - 1 do
  begin
    Zeile := AAusgang[I];
    Fett := I = 0;
    BekenntnisAktiv := False;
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
    while GrafikTrim(Zeile) <> '' do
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
