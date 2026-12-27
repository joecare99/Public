unit AHNSplash;

interface

uses
  SysUtils, Classes, Graphics,
  Controls, Forms, Dialogs, StdCtrls,ExtCtrls;

type

  { TForm8 }

  TForm8=class(TForm)
    lblProgname: TLabel;
    lblAuthor: TLabel;
    lblStreet: TLabel;
    lblPlace: TLabel;
    lblEMail: TLabel;
    imgIcon: TImage;
    lblCopyright: TLabel;
    tmrAutoclose: TTimer;
    imgImage: TImage;
    procedure Timer1OnTimer(Sender : TObject);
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

procedure TForm8.Timer1OnTimer(Sender : TObject);
begin
  Close;
end;

end.
