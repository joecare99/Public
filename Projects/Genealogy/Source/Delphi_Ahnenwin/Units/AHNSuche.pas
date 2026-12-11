unit AHNSuche;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): frame for the hidden search tab (TabSheet7).

  The frame owns Label27 and DBGrid2 and the local view behaviour: setting
  the caption and forwarding the grid double-click. It has no hidden access
  to global Form1 and does not touch DataModule2. The host injects
  DataSource9 explicitly and keeps the BDE paths (TabSheet7Enter,
  DBGrid2DblClick, TabSheet7MouseDown) as address-compatible wrappers.
  The caption strings and the index name live in AHNSucheVM.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, Grids, DBGrids,
  AHNSucheSignale, AHNSucheVM;

type
  TSucheFrame = class(TFrame)
  private
    FOnGridDblClick: TNotifyEvent;
    FVM: TSucheViewModel;
  published
    DBGrid2: TDBGrid; //488 (original component address)
    Label27: TLabel;  //48C (original component address)
    procedure GridDblClick(Sender: TObject);
  public
    destructor Destroy; override;
    procedure SetzeTitel(const ATitel: AnsiString);
    { W3-Zielarchitektur: der View kennt sein ViewModel, aber nicht den Host.
      Das ViewModel kennt diesen View nicht; es meldet Aktionen, die hier
      ausgefuehrt werden. }
    procedure VerbindeViewModel(AVM: TSucheViewModel);
    procedure ViewAktionAusfuehren(Sender: TObject; AAktion: TSucheAktion);
    property VM: TSucheViewModel read FVM;
    property OnGridDblClick: TNotifyEvent read FOnGridDblClick write FOnGridDblClick;
  end;

implementation

{$R ..\Forms\Suche.dfm}

destructor TSucheFrame.Destroy;
begin
  FVM.Free;
  FVM := nil;
  inherited Destroy;
end;

procedure TSucheFrame.VerbindeViewModel(AVM: TSucheViewModel);
begin
  FVM.Free;
  FVM := AVM;
  if Assigned(FVM) then
    FVM.OnAktion := ViewAktionAusfuehren;
end;

procedure TSucheFrame.ViewAktionAusfuehren(Sender: TObject;
  AAktion: TSucheAktion);
begin
  { Der View fuehrt die Aktion aus; das ViewModel hat keinen Control-Zugriff. }
  if AAktion = saGridFokusieren then
    DBGrid2.SetFocus;
end;

procedure TSucheFrame.SetzeTitel(const ATitel: AnsiString);
begin
  Label27.Caption := ATitel;
end;

procedure TSucheFrame.GridDblClick(Sender: TObject);
begin
  { Original binding DBGrid2.OnDblClick = DBGrid2DblClick. The BDE path stays
    in the host and is reached through this callback with the grid as Sender. }
  if Assigned(FOnGridDblClick) then
    FOnGridDblClick(Sender);
end;

end.
