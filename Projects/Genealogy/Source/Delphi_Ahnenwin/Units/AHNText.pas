unit AHNText;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): frame for the "Text" tab (TabSheet6).

  The frame owns Label21 and DBMemo1 and the local view behaviour: setting
  the caption and reporting a memo exit to the host.  It has no hidden access
  to global Form1 and does not touch DataModule2.  The host injects the data
  source/field explicitly and keeps the save path ("speich1") as well as the
  address-compatible DBMemo1 alias and DBMemo1Exit wrapper.  The caption
  formatting lives in AHNTextVM.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, DBCtrls, Controls, Forms;

type
  TTextMemoExitEvent = procedure(Sender: TObject) of object;

  TTextFrame = class(TFrame)
  private
    FOnMemoExit: TTextMemoExitEvent;
  published
    DBMemo1: TDBMemo;  //408 (original component address)
    Label21: TLabel;   //420 (original component address)
    procedure MemoExit(Sender: TObject);
  public
    procedure SetzeTitel(const ATitel: AnsiString);
    property OnMemoExit: TTextMemoExitEvent read FOnMemoExit write FOnMemoExit;
  end;

implementation

{$R ..\Forms\Text.dfm}

procedure TTextFrame.SetzeTitel(const ATitel: AnsiString);
begin
  Label21.Caption := ATitel;
end;

procedure TTextFrame.MemoExit(Sender: TObject);
begin
  { The original binding was OnExit = DBMemo1Exit (006180D0).  The frame
    owns the event; the host supplies the save action through the callback. }
  if Assigned(FOnMemoExit) then
    FOnMemoExit(Self);
end;

end.
