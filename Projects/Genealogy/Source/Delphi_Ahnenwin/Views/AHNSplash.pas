unit AHNSplash;

{-------------------------------------------------------------------------------
  AHNSplash (formerly Unit8) - TForm8, reconstructed from the IDR disassembly
  Source\Projects_AhnenWin\Unit8.pas and the original resource
  Source\Projects_AhnenWin\Form8.dfm.

  The component offsets in the comments are the addresses at which the
  original binary addressed the components. They are the reference for
  every component access in the method listings of the other units.
-------------------------------------------------------------------------------}

interface

uses
  SysUtils, Classes, StdCtrls, ExtCtrls, Forms, Controls, Grids, DB;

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
  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  Form8: TForm8;

implementation

uses AHNProgrammUIStrings, AHNZeichenHelfer;

{$R ..\Forms\Splash.DFM}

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
end;

end.
