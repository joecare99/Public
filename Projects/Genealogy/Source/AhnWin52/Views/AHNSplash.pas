unit AHNSplash;

interface

uses
  SysUtils, Classes, Graphics,
  Controls, Forms, Dialogs, StdCtrls,ExtCtrls;

type

  { TForm8 }

  TForm8=class(TForm)
    lblProgrammname: TLabel;
    lblAutor: TLabel;
    lblStrasse: TLabel;
    lblOrt: TLabel;
    lblEmail: TLabel;
    imgGalerie: TImage;
    lblCopyright: TLabel;
    tmrWert1: TTimer;
    imgPersonenbild: TImage;
    procedure tmrWert1Timer(Sender : TObject);
  private
    { Private declarations }
  public
    constructor Create(AOwner: TComponent); override;
  end ;

var
  Form8: TForm8;

implementation

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.dfm}
{$ENDIF}
{$WARN 5024 OFF}

uses AHNProgrammUIStrings;

constructor TForm8.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Caption := ProgrammBegruessung;
  lblProgrammname.Caption := ProgrammName;
  lblAutor.Caption := Format(ProgrammAutorTitel, [ProgrammAutor]);
  lblStrasse.Caption := ProgrammStrasse;
  lblOrt.Caption := ProgrammOrt;
  lblEmail.Caption := ProgrammEmail;
  lblCopyright.Caption := ProgrammCopyright;
end;

procedure TForm8.tmrWert1Timer(Sender : TObject);
begin
  Close;
end;

end.
