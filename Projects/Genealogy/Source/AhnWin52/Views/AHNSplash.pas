unit AHNSplash;

{-------------------------------------------------------------------------------
  The person picture (imgPersonenbild) plays a small silent animation instead
  of the former static JPEG. The animation resource AHN_SPLASH_ANIM
  (Assets\AHNSplashAnimation.res) is decoded by the shared TAHNAnimation
  class and plays once at original speed (42 ms per frame, 24 fps).

  The application does not close the splash directly. It only calls
  FreigabeZumSchliessen; the splash closes itself at frame 60 (or later)
  once the release has been given, or immediately when the release arrives
  after frame 60. The static LFM picture remains as fallback if the resource
  cannot be loaded.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Types, Classes, Graphics,
  Controls, Forms, Dialogs, StdCtrls, ExtCtrls, AHNAnimation;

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
    FAnim: TAHNAnimation;
    FCloseFreigabe: Boolean;
    procedure SplashShow(Sender: TObject);
    procedure SplashHide(Sender: TObject);
    procedure AnimFrame(Sender: TObject);
    procedure AnimFinished(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure FreigabeZumSchliessen;
  end ;

var
  Form8: TForm8;

implementation

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.dfm}
{$ENDIF}
{$R ..\Assets\AHNSplashAnimation.res}
{$WARN 5024 OFF}

uses AHNProgrammUIStrings;

const
  SplashCloseFrame = 60;
  SplashIntervalMs = 42; { Originalgeschwindigkeit: 24 fps }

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

  FormStyle := fsStayOnTop;
  { Der historische Auto-Close-Timer bleibt nur fuer den Test-Handler
    erhalten und darf den Splash nicht vor der Freigabe schliessen. }
  if tmrWert1 <> nil then tmrWert1.Enabled := False;
  FCloseFreigabe := False;
  FAnim := TAHNAnimation.Create('AHN_SPLASH_ANIM');
  FAnim.TargetImage := imgPersonenbild;
  FAnim.IntervalMs := SplashIntervalMs;
  FAnim.Loop := False;
  {$IFDEF FPC}
  FAnim.OnFrame := @AnimFrame;
  FAnim.OnFinished := @AnimFinished;
  OnShow := @SplashShow;
  OnHide := @SplashHide;
  {$ELSE}
  FAnim.OnFrame := AnimFrame;
  FAnim.OnFinished := AnimFinished;
  OnShow := SplashShow;
  OnHide := SplashHide;
  {$ENDIF}
end;

destructor TForm8.Destroy;
begin
  if FAnim <> nil then
  begin
    FAnim.OnFrame := nil;
    FAnim.OnFinished := nil;
    FAnim.Stop;
    FAnim.Free;
    FAnim := nil;
  end;
  inherited Destroy;
end;

procedure TForm8.FreigabeZumSchliessen;
begin
  FCloseFreigabe := True;
  if FAnim = nil then
  begin
    Close;
    Exit;
  end;
  if FAnim.Finished or (FAnim.FrameIndex >= SplashCloseFrame) then
    Close;
end;

procedure TForm8.AnimFrame(Sender: TObject);
begin
  if FCloseFreigabe and (FAnim <> nil) and
     (FAnim.FrameIndex >= SplashCloseFrame) then
    Close;
end;

procedure TForm8.AnimFinished(Sender: TObject);
begin
  if FCloseFreigabe then
    Close;
end;

procedure TForm8.SplashShow(Sender: TObject);
begin
  if FAnim <> nil then
    FAnim.Start;
end;

procedure TForm8.SplashHide(Sender: TObject);
begin
  if FAnim <> nil then
    FAnim.Stop;
end;

procedure TForm8.tmrWert1Timer(Sender : TObject);
begin
  Close;
end;

end.
