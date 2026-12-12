unit AHNSuche;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): frame for the hidden search tab (TabSheet7).

  The frame owns Label27 and DBGrid2 and the local view behaviour: setting
  the caption, binding the injected data source and forwarding the grid
  double-click. It has no hidden access to global Form1 and does not touch
  DataModule2. The host only owns the BDE objects and injects DataSource9
  through the event chain; the BDE path (TabSheet7Enter, DBGrid2DblClick,
  TabSheet7MouseDown) stays in the host as address-compatible code.

  W3-Zielarchitektur: der View kennt sein ViewModel, aber nicht den Host.
  Das ViewModel kennt diesen View nicht; es meldet Aktionen, die hier
  ausgefuehrt werden:
    saGridFokusieren -> DBGrid2.SetFocus
    Textaktion       -> Label27.Caption
    Quellenaktion    -> DBGrid2.DataSource
  Der Doppelklick wird auf der eigenen Liste des Frames gemeldet; die
  Verdrahtungsunit verbindet das ViewModel damit und den Host mit der
  Aktionsliste des ViewModels.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, Grids, DBGrids, DB,
  AHNSucheSignale, AHNSucheVM;

type
  TSucheFrame = class(TFrame)
  private
    FVM: TSucheViewModel;
    FDoppelklick: TSucheDoppelklickListe;
  published
    DBGrid2: TDBGrid; //488 (original component address)
    Label27: TLabel;  //48C (original component address)
    procedure GridDblClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetzeTitel(const ATitel: AnsiString);
    { W3-Zielarchitektur: der View kennt sein ViewModel. Er abonniert dessen
      Aktionslisten und fuehrt die Aktionen selbst aus. }
    procedure VerbindeViewModel(AVM: TSucheViewModel);
    procedure ViewAktionAusfuehren(Sender: TObject; AAktion: TSucheAktion);
    procedure ViewTitelAusfuehren(Sender: TObject; const AText: AnsiString);
    procedure ViewQuelleAusfuehren(Sender: TObject; AQuelle: Pointer);
    property VM: TSucheViewModel read FVM;
    { Vom View ausgehende Meldungen; das ViewModel abonniert sie. }
    property DoppelklickEreignisse: TSucheDoppelklickListe read FDoppelklick;
  end;

implementation

{$R ..\Forms\Suche.dfm}

constructor TSucheFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDoppelklick := TSucheDoppelklickListe.Create;
end;

destructor TSucheFrame.Destroy;
begin
  { Erst abbestellen, dann deaktivieren - sonst bleiben TMethod-Zeiger
    auf diesen Frame bzw. auf seine Liste haengen. }
  if Assigned(FVM) then
  begin
    FVM.AktionEreignisse.Abbestellen(ViewAktionAusfuehren);
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    FVM.AktionQuellen.Abbestellen(ViewQuelleAusfuehren);
    { Das ViewModel bestellt sich in Destroy von FDoppelklick ab. }
    FVM.Free;
    FVM := nil;
  end;
  FDoppelklick.Free;
  inherited Destroy;
end;

procedure TSucheFrame.VerbindeViewModel(AVM: TSucheViewModel);
begin
  if Assigned(FVM) then
  begin
    FVM.AktionEreignisse.Abbestellen(ViewAktionAusfuehren);
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    FVM.AktionQuellen.Abbestellen(ViewQuelleAusfuehren);
    FVM.Free;
  end;
  FVM := AVM;
  if Assigned(FVM) then
  begin
    FVM.AktionEreignisse.Abonnieren(ViewAktionAusfuehren);
    FVM.AktionTexte.Abonnieren(ViewTitelAusfuehren);
    FVM.AktionQuellen.Abonnieren(ViewQuelleAusfuehren);
  end;
end;

procedure TSucheFrame.ViewAktionAusfuehren(Sender: TObject;
  AAktion: TSucheAktion);
begin
  { Der View fuehrt die Aktion aus; das ViewModel hat keinen Control-Zugriff. }
  if AAktion = saGridFokusieren then
    DBGrid2.SetFocus;
end;

procedure TSucheFrame.ViewTitelAusfuehren(Sender: TObject;
  const AText: AnsiString);
begin
  SetzeTitel(AText);
end;

procedure TSucheFrame.ViewQuelleAusfuehren(Sender: TObject; AQuelle: Pointer);
begin
  { Nur der View interpretiert das neutrale Pointer-Payload. }
  DBGrid2.DataSource := TDataSource(AQuelle);
end;

procedure TSucheFrame.SetzeTitel(const ATitel: AnsiString);
begin
  Label27.Caption := ATitel;
end;

procedure TSucheFrame.GridDblClick(Sender: TObject);
begin
  { Original binding DBGrid2.OnDblClick = GridDblClick. Der View meldet
    den Klick auf seiner eigenen Liste; die Verdrahtungsunit verbindet das
    ViewModel damit, und dessen Aktionsliste den Host-BDE-Handler. }
  FDoppelklick.Melden(DBGrid2);
end;

end.
