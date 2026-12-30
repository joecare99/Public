unit AHNAuswahlVM;

{$mode objfpc}{$H+}
{$codepage utf8}

{ Reine Regeln des Inline-Auswahlfilters. Keine Forms-, BDE- oder UI-Abhaengigkeit. }

interface

uses
  SysUtils, AHNHelpers, AHNAuswahlAktionen;

type
  TAuswahlViewModel = class
  public
    class function Namensteil(const AText: AnsiString): AnsiString; static;
    class function SuchauftragAus(
      const ABegriff: TAuswahlSuchbegriff): TAuswahlSuchauftrag; static;
  end;

implementation

class function TAuswahlViewModel.Namensteil(const AText: AnsiString): AnsiString;
begin
  { Original: ucase(Copy(s,1,1)) + LowerCase(Copy(s,2,30)). }
  Result := AHNHelpers.UmlautObercase(Copy(AText, 1, 1)) +
    LowerCase(Copy(AText, 2, 30));
end;

class function TAuswahlViewModel.SuchauftragAus(
  const ABegriff: TAuswahlSuchbegriff): TAuswahlSuchauftrag;
var
  n: Integer;
  istZahl: Boolean;
begin
  Result.Art := asaKein;
  Result.Nummer := 0;
  Result.Name := '';
  Result.Vorname := '';
  Result.SetzeNummer := False;
  istZahl := False;
  n := 0;
  try
    n := StrToInt(ABegriff.NameOderNummer);
    istZahl := True;
  except
    { Keine Zahl: der Namenspfad wird unten geprueft. }
  end;
  if istZahl then
  begin
    if n > 0 then
    begin
      Result.Art := asaNummer;
      Result.Nummer := n;
      Result.SetzeNummer := ABegriff.Quelle = asqNameExit;
    end;
    Exit;
  end;
  { Der erste EditExit des Originals reagiert auf Nicht-Zahlen nicht. }
  if ABegriff.Quelle = asqNameExit then
    Exit;
  if Trim(ABegriff.NameOderNummer) = '' then
    Exit;
  Result.Art := asaName;
  Result.Name := Namensteil(ABegriff.NameOderNummer);
  Result.Vorname := Namensteil(ABegriff.Vorname);
end;

end.
