unit AHNAdresse;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): frame for the "Adresse" tab (TabSheet8).

  The frame owns Label78, Panel2 and all of its labels, shapes, DB edits and
  the place combo, plus the local view behaviour: setting the caption and
  reporting the combo exit. It has no hidden access to global Form1 and does
  not touch DataModule2. The host injects DataSource1 and all DataFields
  explicitly and keeps the BDE path (ComboBox4Exit) as an address-compatible
  wrapper. The caption rule lives in AHNAdresseVM.

  W3-Zielarchitektur, Schritt 4: der View besitzt sein ViewModel, aber nicht
  den Host. Das VM meldet den fertigen Titel, den der View selbst in sein
  Label schreibt. Den Ort-Exit meldet der View auf seiner eigenen Liste; das
  VM gibt ihn an den Host weiter. Nur AHNAdresseVerdrahtung.pas kennt alle
  drei Seiten.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls,
  AHNAdresseSignale, AHNAdresseVM;

type
  TAdresseFrame = class(TFrame)
  private
    FVM: TAdresseViewModel;
    FOrtExit: TAdresseOrtExitListe;
  published
    Label78: TLabel;  //768 (original component address)
    Panel2: TPanel;   //740 (original component address)
    Label73: TLabel;  //744
    Label74: TLabel;  //748
    Label75: TLabel;  //74C
    Label76: TLabel;  //750
    Label77: TLabel;  //754
    DBEdit64: TDBEdit; //758
    DBEdit65: TDBEdit; //75C
    DBEdit66: TDBEdit; //760
    DBEdit68: TDBEdit; //764
    Shape9: TShape;   //7EC
    Label82: TLabel;  //7F0
    Label83: TLabel;  //7F4
    Label84: TLabel;  //7F8
    DBEdit1: TDBEdit; //7FC (adresskompatibler Alias im Host)
    DBEdit11: TDBEdit; //800
    DBEdit15: TDBEdit; //804
    Shape10: TShape;  //808
    Shape11: TShape;  //80C
    Label86: TLabel;  //810
    Label87: TLabel;  //814
    Label85: TLabel;  //818
    Label88: TLabel;  //81C
    Label89: TLabel;  //820
    Label90: TLabel;  //824
    Label91: TLabel;  //828
    Label92: TLabel;  //82C
    Label93: TLabel;  //830
    ComboBox26: TComboBox; //8AC (adresskompatibler Alias im Host)
    procedure OrtExit(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetzeTitel(const ATitel: AnsiString);
    { Der View kennt sein ViewModel und abonniert dessen Aktionsliste. }
    procedure VerbindeViewModel(AVM: TAdresseViewModel);
    procedure ViewTitelAusfuehren(Sender: TObject; const AText: AnsiString);
    property VM: TAdresseViewModel read FVM;
    { Vom View ausgehende Meldung; das VM abonniert sie. }
    property OrtExitEreignisse: TAdresseOrtExitListe read FOrtExit;
  end;

implementation

{$R ..\Forms\Adresse.dfm}

constructor TAdresseFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FOrtExit := TAdresseOrtExitListe.Create;
end;

destructor TAdresseFrame.Destroy;
begin
  { Erst abbestellen, dann deaktivieren - sonst bleibt ein TMethod-Zeiger
    auf diesen Frame bzw. seine Liste haengen. }
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    { Das VM bestellt sich in Destroy von FOrtExit ab. }
    FVM.Free;
    FVM := nil;
  end;
  FOrtExit.Free;
  inherited Destroy;
end;

procedure TAdresseFrame.VerbindeViewModel(AVM: TAdresseViewModel);
begin
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    FVM.Free;
  end;
  FVM := AVM;
  if Assigned(FVM) then
    FVM.AktionTexte.Abonnieren(ViewTitelAusfuehren);
end;

procedure TAdresseFrame.ViewTitelAusfuehren(Sender: TObject;
  const AText: AnsiString);
begin
  SetzeTitel(AText);
end;

procedure TAdresseFrame.SetzeTitel(const ATitel: AnsiString);
begin
  Label78.Caption := ATitel;
end;

procedure TAdresseFrame.OrtExit(Sender: TObject);
begin
  { Original binding ComboBox26.OnExit = ComboBox4Exit. Der View meldet den
    Exit auf seiner eigenen Liste; das VM gibt ihn an den Host weiter. }
  FOrtExit.Melden(Sender);
end;

end.
