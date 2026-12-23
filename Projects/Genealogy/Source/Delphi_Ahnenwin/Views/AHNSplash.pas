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
    lblAHNENWIN51: TLabel; //2F0
    lblDrHeribertReitmeier: TLabel; //2F4
    lblPerlacherStr122e: TLabel; //2F8
    lblD81539M252nchen: TLabel; //2FC
    lblEmailReitmeierHeriberttonlin: TLabel; //300
    imgGalerie: TImage; //304
    lblWert2: TLabel; //308
    tmrWert1: TTimer; //30C
    imgPersonenbild: TImage; //310
  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  Form8: TForm8;

implementation

uses AHNProgrammUIStrings;

{$R ..\Forms\Splash.DFM}

constructor TForm8.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Caption := ProgrammBegruessung;
  lblAHNENWIN51.Caption := ProgrammName;
  lblDrHeribertReitmeier.Caption := Format(ProgrammAutorTitel, [ProgrammAutor]);
  lblPerlacherStr122e.Caption := ProgrammStrasse;
  lblD81539M252nchen.Caption := ProgrammOrt;
  lblEmailReitmeierHeriberttonlin.Caption := ProgrammEmail;
  lblWert2.Caption := ProgrammCopyright;
end;

end.
