unit AHW52GlobaleSucheViewModel;

{ Portierungszusatz fuer den Suchdialog TForm18: Der Dialog spricht nur mit
  diesem ViewModel, das die globale Suche an das Hauptfenster-ViewModel
  weiterreicht (MVVM-Kette Dialog -> ViewModel -> Hauptfenster-ViewModel ->
  Model -> Datenmodul). }

{$mode objfpc}{$H+}
{$codepage utf8}

interface

uses
  AHNGlobaleSucheVertrag, AHW52HauptfensterViewModel;

type
  IAHW52GlobaleSucheViewModel = interface
    ['{8D4E2B6A-6F1C-4E5A-9B3D-1A7C5E9F2D41}']
    function FuehreGlobaleSucheAus(
      const AAuftrag: TGlobaleSucheAuftrag): Integer;
    function GlobaleSuchergebnisseAnzahl: Integer;
    procedure LeseGlobaleSuchergebnisse(
      out AErgebnisse: TGlobaleSucheErgebnisse);
    procedure SchreibeGlobaleSucheExport(const ADateiname: string);
  end;

  TAHW52GlobaleSucheViewModel = class(TInterfacedObject,
    IAHW52GlobaleSucheViewModel)
  private
    FHost: TAHW52HauptfensterViewModel;
  public
    constructor Create(AHost: TAHW52HauptfensterViewModel);
    function FuehreGlobaleSucheAus(
      const AAuftrag: TGlobaleSucheAuftrag): Integer;
    function GlobaleSuchergebnisseAnzahl: Integer;
    procedure LeseGlobaleSuchergebnisse(
      out AErgebnisse: TGlobaleSucheErgebnisse);
    procedure SchreibeGlobaleSucheExport(const ADateiname: string);
  end;

implementation

uses SysUtils;

constructor TAHW52GlobaleSucheViewModel.Create(
  AHost: TAHW52HauptfensterViewModel);
begin
  inherited Create;
  if AHost = nil then
    raise EArgumentNilException.Create('AHost');
  FHost := AHost;
end;

function TAHW52GlobaleSucheViewModel.FuehreGlobaleSucheAus(
  const AAuftrag: TGlobaleSucheAuftrag): Integer;
begin
  Result := FHost.FuehreGlobaleSucheAus(AAuftrag);
end;

function TAHW52GlobaleSucheViewModel.GlobaleSuchergebnisseAnzahl: Integer;
begin
  Result := FHost.GlobaleSuchergebnisseAnzahl;
end;

procedure TAHW52GlobaleSucheViewModel.LeseGlobaleSuchergebnisse(
  out AErgebnisse: TGlobaleSucheErgebnisse);
begin
  FHost.LeseGlobaleSuchergebnisse(AErgebnisse);
end;

procedure TAHW52GlobaleSucheViewModel.SchreibeGlobaleSucheExport(
  const ADateiname: string);
begin
  FHost.SchreibeGlobaleSucheExport(ADateiname);
end;

end.
