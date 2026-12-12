unit AHNText;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): frame for the "Text" tab (TabSheet6).

  The frame owns Label21 and DBMemo1 and the local view behaviour: setting
  the caption and reporting a memo exit to the host.  It has no hidden access
  to global Form1 and does not touch DataModule2.  The host injects the data
  source/field explicitly and keeps the save path ("speich1") as well as the
  address-compatible DBMemo1 alias and DBMemo1Exit wrapper.  The caption
  formatting lives in AHNTextVM.

  W3-Zielarchitektur, Schritt 5: der View besitzt sein ViewModel, aber nicht
  den Host.  Das VM meldet den fertigen Titel, den der View selbst in sein
  Label schreibt.  Den Memo-Exit meldet der View auf seiner eigenen Liste;
  das VM gibt ihn an den Host weiter.  Nur AHNTextVerdrahtung.pas kennt alle
  drei Seiten.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, DBCtrls, Controls, Forms,
  AHNTextSignale, AHNTextVM;

type
  TTextFrame = class(TFrame)
  private
    FVM: TTextViewModel;
    FMemoExitListe: TTextMemoExitListe;
  published
    DBMemo1: TDBMemo;  //408 (original component address)
    Label21: TLabel;   //420 (original component address)
    procedure MemoExit(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure SetzeTitel(const ATitel: AnsiString);
    { Der View kennt sein ViewModel und abonniert dessen Aktionsliste. }
    procedure VerbindeViewModel(AVM: TTextViewModel);
    procedure ViewTitelAusfuehren(Sender: TObject; const AText: AnsiString);
    property VM: TTextViewModel read FVM;
    { Vom View ausgehende Meldung; das VM abonniert sie. }
    property MemoExitEreignisse: TTextMemoExitListe read FMemoExitListe;
  end;

implementation

{$R ..\Forms\Text.dfm}

constructor TTextFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FMemoExitListe := TTextMemoExitListe.Create;
end;

destructor TTextFrame.Destroy;
begin
  { Erst abbestellen, dann deaktivieren - sonst bleibt ein TMethod-Zeiger
    auf diesen Frame bzw. seine Liste haengen. }
  if Assigned(FVM) then
  begin
    FVM.AktionTexte.Abbestellen(ViewTitelAusfuehren);
    { Das VM bestellt sich in Destroy von FMemoExitListe ab. }
    FVM.Free;
    FVM := nil;
  end;
  FMemoExitListe.Free;
  inherited Destroy;
end;

procedure TTextFrame.VerbindeViewModel(AVM: TTextViewModel);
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

procedure TTextFrame.ViewTitelAusfuehren(Sender: TObject;
  const AText: AnsiString);
begin
  SetzeTitel(AText);
end;

procedure TTextFrame.SetzeTitel(const ATitel: AnsiString);
begin
  Label21.Caption := ATitel;
end;

procedure TTextFrame.MemoExit(Sender: TObject);
begin
  { Original binding DBMemo1.OnExit = DBMemo1Exit (006180D0).  Der View
    meldet den Exit auf seiner eigenen Liste; das VM gibt ihn an den Host
    weiter, mit dem Memo als Sender. }
  FMemoExitListe.Melden(Sender);
end;

end.
