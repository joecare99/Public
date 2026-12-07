unit AHNViewModel;

{-------------------------------------------------------------------------------
  AHNViewModel - Basisklasse der ViewModels (MVVM-Schichtung).

  Das ViewModel enthaelt die fachliche Logik, die bisher in den Form-Methoden
  stand. Es ist ohne Forms und ohne UI testbar. Das Model bleibt DataModule2;
  die Forms (Views) rufen nur noch die Methoden des ViewModels auf.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, AHNGlobals, AHNHelpers;

type
  TViewModelBase = class(TPersistent)
  private
    FJahr: Integer;
  protected
    property Jahr: Integer read FJahr write FJahr;
  public
    constructor Create(AJahr: Integer); virtual;
    { Reine Formatierungsdienste, von den ViewModels gemeinsam genutzt. }
    function Zahl6(ANummer: Integer): AnsiString; virtual;
    function FilterText: AnsiString; virtual;
    function NormalisiereDatumUnit1(const ADatum: AnsiString): AnsiString; virtual;
    function NormalisiereDatumUnit19(const ADatum: AnsiString): AnsiString; virtual;
    class function DatumAusFeldern(const ATag, AMonat, AJahr: AnsiString;
      AUnit19: Boolean): AnsiString; static;
  end;

implementation

constructor TViewModelBase.Create(AJahr: Integer);
begin
  inherited Create;
  FJahr := AJahr;
end;

function TViewModelBase.Zahl6(ANummer: Integer): AnsiString;
begin
  Result := AHNHelpers.Zahl6(ANummer);
end;

function TViewModelBase.FilterText: AnsiString;
begin
  Result := jahrFilterText(FJahr);
end;

function TViewModelBase.NormalisiereDatumUnit1(const ADatum: AnsiString): AnsiString;
begin
  Result := AHNHelpers.DatumNormalisiertUnit1(ADatum);
end;

function TViewModelBase.NormalisiereDatumUnit19(const ADatum: AnsiString): AnsiString;
begin
  Result := AHNHelpers.DatumNormalisiertUnit19(ADatum);
end;

class function TViewModelBase.DatumAusFeldern(const ATag, AMonat, AJahr: AnsiString;
  AUnit19: Boolean): AnsiString;
var
  roh: AnsiString;
begin
  roh := ATag + '.' + AMonat + '.' + AJahr;
  if AUnit19 then
    Result := AHNHelpers.DatumNormalisiertUnit19(roh)
  else
    Result := AHNHelpers.DatumNormalisiertUnit1(roh);
end;

end.
