unit AHNListenParameterVM;

{-------------------------------------------------------------------------------
  AHNListenParameterVM (formerly Unit19VM) - ViewModel des Parameter-/Listenformulars TForm19.

  Die Formatierungslogik der Nachfahren- und Vorfahrenlisten wohnt hier,
  nicht im Form. TForm19 bleibt die View und delegiert. Alle Methoden sind
  ohne sichtbare UI testbar (DUnit, Tests\TestViewModel.pas).
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNViewModel, AHNHelpers, AHNGlobals;

type
  TForm19ViewModel = class(TViewModelBase)
  private
    FListenArt: AnsiString;
    FGenerationen: Integer;
  public
    constructor Create(AJahr, AGenerationen: Integer;
      const AListenArt: AnsiString); reintroduce; virtual;
    property ListenArt: AnsiString read FListenArt;
    property Generationen: Integer read FGenerationen;

    { 'TT.MM.JJJJ' aus drei DB-Feldern, mit Unit19-Normalisierer. }
    function DatumsZeile(const ATag, AMonat, AJahr: AnsiString): AnsiString;
    { 6-stellige Nummer, wie sie in den Ketten der Listen steht. }
    function FormatierteNummer(ANummer: Integer): AnsiString;
    { Name + Vornamen, optional in Versalien mit Umlauten. }
    function NamensZeile(const AName, AVorname, AZusatz: AnsiString;
      AVersalien: Boolean): AnsiString;
    { Wahr, wenn die alphabetische Liste gewaehlt ist. }
    function IstAlphabetisch: Boolean;
  end;

implementation

constructor TForm19ViewModel.Create(AJahr, AGenerationen: Integer;
  const AListenArt: AnsiString);
begin
  inherited Create(AJahr);
  FGenerationen := AGenerationen;
  FListenArt := AListenArt;
end;

function TForm19ViewModel.DatumsZeile(const ATag, AMonat, AJahr: AnsiString): AnsiString;
begin
  Result := DatumAusFeldern(ATag, AMonat, AJahr, True);
end;

function TForm19ViewModel.FormatierteNummer(ANummer: Integer): AnsiString;
begin
  Result := Zahl6(ANummer);
end;

function TForm19ViewModel.NamensZeile(const AName, AVorname, AZusatz: AnsiString;
  AVersalien: Boolean): AnsiString;
var
  n: AnsiString;
begin
  if AVersalien then
    n := AHNHelpers.UmlautObercase(AName)
  else
    n := AName;
  Result := Trim(n + AZusatz + ' ' + AVorname);
end;

function TForm19ViewModel.IstAlphabetisch: Boolean;
begin
  Result := FListenArt = 'alphabetisch';
end;

end.
