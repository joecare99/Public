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
    { Public declarations }
  end ;

var
  Form8: TForm8;

implementation

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.dfm}
{$ENDIF}

procedure TForm8.tmrWert1Timer(Sender : TObject);
begin
  Close;
end;

end.
