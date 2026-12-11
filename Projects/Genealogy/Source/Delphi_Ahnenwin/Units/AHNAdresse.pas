unit AHNAdresse;

{-------------------------------------------------------------------------------
  W3 continuation (2026-12-10): frame for the "Adresse" tab (TabSheet8).

  The frame owns Label78, Panel2 and all of its labels, shapes, DB edits and
  the place combo, plus the local view behaviour: setting the caption and
  forwarding the combo exit. It has no hidden access to global Form1 and does
  not touch DataModule2. The host injects DataSource1 and all DataFields
  explicitly and keeps the BDE path (ComboBox4Exit) as an address-compatible
  wrapper. The caption rule lives in AHNAdresseVM.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, ExtCtrls, DBCtrls;

type
  TAdresseFrame = class(TFrame)
  private
    FOnOrtExit: TNotifyEvent;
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
    procedure SetzeTitel(const ATitel: AnsiString);
    property OnOrtExit: TNotifyEvent read FOnOrtExit write FOnOrtExit;
  end;

implementation

{$R ..\Forms\Adresse.dfm}

procedure TAdresseFrame.SetzeTitel(const ATitel: AnsiString);
begin
  Label78.Caption := ATitel;
end;

procedure TAdresseFrame.OrtExit(Sender: TObject);
begin
  { Original binding ComboBox26.OnExit = ComboBox4Exit. The BDE path stays
    in the host and is reached through this callback with the combo as Sender. }
  if Assigned(FOnOrtExit) then
    FOnOrtExit(Sender);
end;

end.
