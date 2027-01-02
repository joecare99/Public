unit AHNSplash;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{-------------------------------------------------------------------------------
  AHNSplash (formerly Unit8) - TForm8, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit8.pas and the original resource
  Source\Projects_AhnenWin\Form8.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.

  The person picture (imgPersonenbild) plays a small silent animation instead
  of the former static JPEG. The animation resource AHN_SPLASH_ANIM
  (Ressourcen\AHNSplashAnimation.res) is decoded by the shared TAHNAnimation
  class and plays once at original speed (42 ms per frame, 24 fps).

  The main form no longer closes the splash directly. It only calls
  FreigabeZumSchliessen; the splash closes itself at frame 60 (or later)
  once the release has been given, or immediately when the release arrives
  after frame 60. The static DFM picture remains as fallback if the resource
  cannot be loaded.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Types, Classes, StdCtrls, ExtCtrls, Forms, Controls, Grids, DB,
  Graphics, AHNAnimation;

type
  TForm8 = class(TForm)
  published
    lblProgrammname: TLabel; //2F0
    lblAutor: TLabel; //2F4
    lblStrasse: TLabel; //2F8
    lblOrt: TLabel; //2FC
    lblEmail: TLabel; //300
    imgGalerie: TImage; //304
    lblCopyright: TLabel; //308
    tmrWert1: TTimer; //30C
    imgPersonenbild: TImage; //310
  private
    FAnim: TAHNAnimation;
    FCloseFreigabe: Boolean;
    procedure SplashShow(Sender: TObject);
    procedure SplashHide(Sender: TObject);
    procedure AnimFrame(Sender: TObject);
    procedure AnimFinished(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    { Signal of the main form: the splash may close as soon as the animation
      has reached its end. It does not close the splash immediately while the
      animation is still running. }
    procedure FreigabeZumSchliessen;
  end;

var
  Form8: TForm8;

implementation

uses AHNProgrammUIStrings, AHNZeichenHelfer, AHNProfil;

{$R ..\Forms\Splash.DFM}
{$R ..\Ressourcen\AHNSplashAnimation.res}

const
  SplashCloseFrame = 60;
  SplashIntervalMs = 42; { Originalgeschwindigkeit: 24 fps }

constructor TForm8.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Caption := ProgrammBegruessung;
  lblProgrammname.Caption := MaskiereTastenkurzzeichen(ProgrammName);
  lblAutor.Caption := MaskiereTastenkurzzeichen(Format(ProgrammAutorTitel, [ProgrammAutor]));
  lblStrasse.Caption := MaskiereTastenkurzzeichen(ProgrammStrasse);
  lblOrt.Caption := MaskiereTastenkurzzeichen(ProgrammOrt);
  lblEmail.Caption := MaskiereTastenkurzzeichen(ProgrammEmail);
  lblCopyright.Caption := MaskiereTastenkurzzeichen(ProgrammCopyright);

  FormStyle := fsStayOnTop;
  FCloseFreigabe := False;
  FAnim := TAHNAnimation.Create('AHN_SPLASH_ANIM');
  FAnim.TargetImage := imgPersonenbild;
  FAnim.IntervalMs := SplashIntervalMs;
  FAnim.Loop := False;
  FAnim.OnFrame := AnimFrame;
  FAnim.OnFinished := AnimFinished;
  OnShow := SplashShow;
  OnHide := SplashHide;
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
  AHNProfilLog(Format('Splash: Freigabe erhalten (Frame %d)',
    [FAnim.FrameIndex]));
  if FAnim.Finished or (FAnim.FrameIndex >= SplashCloseFrame) then
  begin
    AHNProfilLog(Format('Splash: schliesse sofort (Frame %d)',
      [FAnim.FrameIndex]));
    Close;
  end;
end;

procedure TForm8.AnimFrame(Sender: TObject);
begin
  if FCloseFreigabe and (FAnim <> nil) and
     (FAnim.FrameIndex >= SplashCloseFrame) then
  begin
    AHNProfilLog(Format('Splash: schliesse bei Frame %d',
      [FAnim.FrameIndex]));
    Close;
  end;
end;

procedure TForm8.AnimFinished(Sender: TObject);
begin
  AHNProfilLog(Format('Splash: Animation fertig (Frame %d)',
    [FAnim.FrameIndex]));
  if FCloseFreigabe then
  begin
    AHNProfilLog('Splash: Freigabe vorhanden, schliesse jetzt');
    Close;
  end;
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
  AHNProfilLog('Splash: geschlossen');
end;

end.
