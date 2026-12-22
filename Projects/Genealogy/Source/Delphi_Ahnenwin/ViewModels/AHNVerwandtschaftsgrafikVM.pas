unit AHNVerwandtschaftsgrafikVM;

{-------------------------------------------------------------------------------
  AHNVerwandtschaftsgrafikVM (formerly Unit13VM) - ViewModel der Verwandtschafts-Grafik (TForm13).

  Die Index-Arithmetik der 408-Byte-Chart-Zeilen und die 2^Ebenen-
  Berechnung werden hier als reine, testbare Dienste angeboten.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Math, AHNViewModel, AHNGlobals, AHNHelpers;

type
  TForm13ViewModel = class(TViewModelBase)
  public
    constructor Create(AJahr: Integer); reintroduce; virtual;
    { Zeilenindex der ersten Generation mit Ebene > 1. }
    class function PowerIndex(AGeneration: Integer): Int64; static;
    { Flat-dword-Index einer Chart-Zeile (102 dwords pro Zeile). }
    class function FlatIndex(AZeile, ADword: Integer): Integer; static;
    { Index der gepaerten "Verdoppelungs"-Zeile. }
    class function VerdoppelIndex(AZeile, ADword: Integer): Integer; static;
    { Index der Propagations-Zeile. }
    class function PropagationsIndex(AZeile, ADword: Integer): Integer; static;
    { Name line with control markers around a regular-style faith suffix. }
    class function NameMitBekenntnis(const AName, ABekenntnis,
      AVorname: AnsiString): AnsiString; static;
    class function SichtbarerNameText(const AText: AnsiString): AnsiString; static;
  end;

implementation

constructor TForm13ViewModel.Create(AJahr: Integer);
begin
  inherited Create(AJahr);
end;

class function TForm13ViewModel.PowerIndex(AGeneration: Integer): Int64;
begin
  Result := Round(Power(2.0, AGeneration - 1));
end;

class function TForm13ViewModel.FlatIndex(AZeile, ADword: Integer): Integer;
begin
  Result := 102 * AZeile + ADword;
end;

class function TForm13ViewModel.VerdoppelIndex(AZeile, ADword: Integer): Integer;
begin
  Result := 132 * AZeile + ADword;
end;

class function TForm13ViewModel.PropagationsIndex(AZeile, ADword: Integer): Integer;
begin
  Result := 66 * AZeile + ADword;
end;

class function TForm13ViewModel.NameMitBekenntnis(const AName,
  ABekenntnis, AVorname: AnsiString): AnsiString;
begin
  Result := AName;
  if Trim(ABekenntnis) <> '' then
    Result := Result + ' ' + #1 + '(' + Trim(ABekenntnis) + ')' + #2;
  if Trim(AVorname) <> '' then
    Result := Result + ' ' + AVorname;
end;

class function TForm13ViewModel.SichtbarerNameText(
  const AText: AnsiString): AnsiString;
begin
  Result := StringReplace(AText, #1, '', [rfReplaceAll]);
  Result := StringReplace(Result, #2, '', [rfReplaceAll]);
  Result := StringReplace(Result, #160, ' ', [rfReplaceAll]);
end;

end.
